#!/usr/bin/env bash
set -euo pipefail
export LC_ALL=C.UTF-8 DEBUGINFOD_URLS=

display_command() {
    printf '\n$'
    printf ' %q' "$@"
    printf '\n'
    "$@"
}

build() {
    cmake -S "lab$1/src" -B "out/$2"
    cmake --build "out/$2" --parallel 4
}

capture_serial() {
    local elf=$1 file=$2 timeout_status=0
    timeout 3s bash tools/qemu.sh "$elf" </dev/null > "$file" 2> "$file.qemu.log" || timeout_status=$?
    if [[ "$timeout_status" != 124 || ! -s "$file" ]]; then
        printf 'QEMU capture failed (exit %s): %s\n' "$timeout_status" "$elf" >&2
        cat "$file.qemu.log" >&2
        return 1
    fi
}

debug_elf() {
    local elf=$1 log=$2 port=$3
    shift 3
    (
        bash tools/qemu.sh "$elf" -S -gdb "tcp:127.0.0.1:$port" > "$log.serial.uart" 2> "$log.qemu.log" </dev/null &
        local guest=$!
        trap 'kill "$guest" 2>/dev/null || true; wait "$guest" 2>/dev/null || true' EXIT
        sleep 0.6
        kill -0 "$guest"
        local cmd=(gdb-multiarch -q -nx -batch "$elf" -ex 'set print frame-info location'
                   -ex 'set filename-display basename' -ex "target remote 127.0.0.1:$port")
        for instruction in "$@"; do cmd+=(-ex "$instruction"); done
        cmd+=(-ex detach)
        printf '\n$ gdb-multiarch -q -nx -batch %s\n' "$elf"
        timeout 20s "${cmd[@]}" 2>&1 | tee "$log"
    )
}

if [[ ${1-} == frame ]]; then
    slot=$2
    cd "$3/03-qemu-labs"
    evidence=$4
    resources=$5
    logs=$evidence/logs
    {
        printf '%s | miniEuler course | actual terminal session\n' "$slot"
        case "$slot" in
            S00)
                display_command uname -smr
                grep '^PRETTY_NAME=' /etc/os-release
                for t in cmake aarch64-linux-gnu-gcc qemu-system-aarch64 gdb-multiarch; do
                    "$t" --version | sed -n '1p'
                done
                (cd "$resources"; display_command sha256sum 03-qemu-labs.zip)
                printf '\n$ cmake -S lab1/src -B out/s00-proof\n'
                cmake -S lab1/src -B out/s00-proof 2>&1 | tee "$logs/S00-configure.txt" |
                    grep -E 'compiler identification|Configuring done|Generating done'
                printf '\n$ cmake --build out/s00-proof --parallel 4\n'
                cmake --build out/s00-proof --parallel 4 2>&1 | tee "$logs/S00-build.txt" |
                    grep -E '^\[|warning:'
                display_command ls -lh out/s00-proof/miniEuler.{elf,bin,map}
                printf '\n$ aarch64-linux-gnu-readelf -h -lW out/s00-proof/miniEuler.elf\n'
                aarch64-linux-gnu-readelf -h -lW out/s00-proof/miniEuler.elf > "$logs/S00-elf.txt"
                awk '/Class:|Machine:|Entry point address:|^  LOAD /' "$logs/S00-elf.txt"
                if ! grep -q 'INTERP' "$logs/S00-elf.txt"; then printf 'No INTERP program header\n'; fi
                ;;
            S01)
                printf '\n03 original marker OS-L1 / 03 temporary marker OS-TEAM-A\n'
                for name in default marker; do
                    elf=out/capture-lab1-$name/miniEuler.elf
                    capture_serial "$elf" "$logs/S01-$name.uart"
                    printf '\n$ timeout 3s bash tools/qemu.sh %s\n' "$elf"
                    cat "$logs/S01-$name.uart"
                    printf 'UART suffix: '
                    tail -c 2 "$logs/S01-$name.uart" | od -An -tx1
                    (cd "out/capture-lab1-$name"; sha256sum miniEuler.elf miniEuler.bin)
                done
                printf '\n03 comparison build: initial instruction and main breakpoint\n'
                debug_elf out/capture-lab1-marker/miniEuler.elf "$logs/S01-gdb.txt" 12401 \
                    'set listsize 0' 'x/i $pc' 'break main' 'continue' \
                    'info registers pc sp' 'printf "Stack top (__os_sys_sp_end): %p\n", &__os_sys_sp_end' \
                    'x/s &out_str'
                old="$3/02-qemu-port"
                (cd "$old"; capture_serial out/capture-lab1/miniEuler.elf "$logs/S01-02.uart")
                printf '\n02 port UART suffix: '
                tail -c 2 "$logs/S01-02.uart" | od -An -tx1
                grep -q 'Breakpoint 1, main' "$logs/S01-gdb.txt"
                ;;
            S02)
                printf '\n03 print experiment | inputs: 512 and 511 ASCII A characters\n'
                for len in 512 511; do
                    elf=out/capture-lab2-$len/miniEuler.elf
                    printf '\n$ timeout 3s bash tools/qemu.sh %s\n' "$elf"
                    capture_serial "$elf" "$logs/S02-$len.uart"
                    printf '\nPython byte count from serial: BEGIN> to <END\n'
                    python3 - "$logs/S02-$len.uart" "$len" <<'PY'
from pathlib import Path
import re
import sys

raw = Path(sys.argv[1]).read_bytes()
match = re.search(rb"(formats: [^\r\n]+\n\r)BEGIN>(A+)(<END rc=\d+\n\r)", raw)
assert match and match[1] == b"formats: -7 42 2a OK\n\r"
assert len(match[2]) == 511 and match[3] == b"<END rc=0\n\r"
print("Formats:", repr(match[1]))
print("Input:", sys.argv[2], "| Bytes from BEGIN> to <END:", len(match[2]))
print("Return:", repr(match[3]))
PY
                done
                ;;
            S04)
                printf '\n03 default lab4 | svc #0 twice, with x8=1 and x8=99\n'
                elf=out/capture-lab4/miniEuler.elf
                inspect=('printf "ESR=0x%lx ELR=0x%lx SPSR=0x%lx x8=0x%lx x0=0x%lx\n", excRegs->esr, excRegs->elr, excRegs->spsr, excRegs->xregs[22], excRegs->xregs[30]' 'x/s excRegs->xregs[30]')
                debug_elf "$elf" "$logs/S04-gdb.txt" 12404 \
                    'set listsize 0' 'break OsExcHandleFromLowElEntry' 'continue' \
                    "${inspect[@]}" 'continue' "${inspect[@]}"
                printf '\n$ timeout 3s bash tools/qemu.sh %s\n' "$elf"
                capture_serial "$elf" "$logs/S04-serial.uart"
                tr -d '\r' < "$logs/S04-serial.uart" | sed -n '/^Catch a SVC call/,$p'
                printf '\n$ aarch64-linux-gnu-objdump -d %s\n' "$elf"
                aarch64-linux-gnu-objdump -d "$elf" > "$logs/S04-asm.txt"
                grep -E '^\s*4020017[048c]:' "$logs/S04-asm.txt"
                test "$(grep -c '^Breakpoint 1, OsExcHandleFromLowElEntry' "$logs/S04-gdb.txt")" = 2
                ;;
        esac
    } 2>&1 | tee "$logs/$slot-terminal.txt"
    touch "$evidence/$slot.ready"
    exit 0
fi

resources=$1
evidence=$2
if [[ ${CAPTURE_RESUME:-0} == 1 ]]; then
    work=$(cat "$evidence/workspace.txt")
else
mkdir "$evidence"
mkdir "$evidence/logs"
work=$(mktemp -d "$HOME/os-terminal-a.XXXXXX")
printf '%s\n' "$work" > "$evidence/workspace.txt"
python3 -m zipfile -e "$resources/03-qemu-labs.zip" "$work"
python3 -m zipfile -e "$resources/02-qemu-port.zip" "$work"
cd "$work/03-qemu-labs"
{
    build 1 capture-lab1-default
    sed -i 's/OS-L1/OS-TEAM-A/' lab1/src/main.c
    build 1 capture-lab1-marker
    sed -i 's/OS-TEAM-A/OS-L1/' lab1/src/main.c
    build 2 capture-lab2-512
    sed -i -e 's/i < 512/i < 511/' -e 's/sample\[512\] =/sample[511] =/' lab2/src/main.c
    build 2 capture-lab2-511
    sed -i -e 's/i < 511/i < 512/' -e 's/sample\[511\] =/sample[512] =/' lab2/src/main.c
    build 4 capture-lab4
    (cd "$work/02-qemu-port"; build 1 capture-lab1)
} > "$evidence/logs/build-variants.txt" 2>&1
fi
for slot in S00 S01 S02 S04; do
    if [[ -s "$evidence/$slot.png" && ${CAPTURE_FORCE:-0} != 1 ]]; then continue; fi
    rm -f -- "$evidence/$slot.ready"
    case "$slot" in
        S00) rows=39 ;;
        S01) rows=36 ;;
        S02) rows=19 ;;
        S04) rows=37 ;;
    esac
    terminal_title="Live experiment capture $slot"
    xterm -fa 'DejaVu Sans Mono' -fs 14 -geometry "106x$rows+0+0" \
        -bg '#111a24' -fg '#e2eaf0' -bd '#111a24' -b 12 -title "$terminal_title" -hold \
        -e bash "$0" frame "$slot" "$work" "$evidence" "$resources" &
    terminal=$!
    for attempt in $(seq 1 200); do
        [[ -e "$evidence/$slot.ready" ]] && break
        kill -0 "$terminal"
        sleep 0.2
    done
    if [[ ! -e "$evidence/$slot.ready" ]]; then
        cat "$evidence/logs/$slot-terminal.txt"
        kill "$terminal"
        exit 1
    fi
    sleep 0.3
    xwd -silent -name "$terminal_title" | convert xwd:- "$evidence/$slot.png"
    kill "$terminal"
    wait "$terminal" || true
    printf 'Captured live xterm window %s\n' "$slot"
done
