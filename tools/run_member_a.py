import difflib
import hashlib
import os
from pathlib import Path
import re
import shlex
import socket
import subprocess
import sys
import tempfile
import time
from zipfile import ZipFile

resources, evidence, marker = Path(sys.argv[1]), Path(sys.argv[2]), sys.argv[3]
assert re.fullmatch(r"[A-Za-z0-9_-]+", marker) and marker != "OS-L1"
root = Path(tempfile.mkdtemp(prefix="os-course-a-", dir=Path.home()))
evidence.mkdir(exist_ok=False)
env = dict(os.environ, LC_ALL="C", DEBUGINFOD_URLS="")
manifest = evidence / "commands.txt"


def trace(cwd, command):
    with manifest.open("a") as stream:
        print(f"[{cwd}] $ {shlex.join(map(str, command))}", file=stream)


def run(cwd, command, output):
    trace(cwd, command)
    with output.open("wb") as stream:
        subprocess.run(command, cwd=cwd, env=env, stdout=stream, stderr=subprocess.STDOUT, check=True)


def extract(name):
    with ZipFile(resources / (name + ".zip")) as archive:
        archive.extractall(root)
    return root / name


def build(src, lab, target, dest):
    dest.mkdir(parents=True)
    run(src, ["cmake", "-S", f"lab{lab}/src", "-B", target], dest / "configure.log")
    run(src, ["cmake", "--build", target, "--parallel", "4", "--verbose"], dest / "build.log")
    elf = f"{target}/miniEuler.elf"
    run(src, ["aarch64-linux-gnu-readelf", "-h", "-lW", elf], dest / "elf.txt")
    run(src, ["aarch64-linux-gnu-objdump", "-d", elf], dest / "asm.txt")
    run(src, ["aarch64-linux-gnu-strings", elf], dest / "strings.txt")
    run(src / target, ["sha256sum", "miniEuler.elf", "miniEuler.bin"], dest / "SHA256SUMS")
    return elf


def uart(src, elf, dest):
    command = ["timeout", "3", "bash", "tools/qemu.sh", elf]
    trace(src, command)
    with (dest / "serial.uart").open("wb") as output, (dest / "qemu.log").open("wb") as err:
        completed = subprocess.run(command, cwd=src, env=env, stdin=subprocess.DEVNULL, stdout=output, stderr=err)
    assert completed.returncode == 124, (elf, completed.returncode)
    raw = (dest / "serial.uart").read_bytes()
    (dest / "serial.hex").write_text(raw.hex(" ") + "\n")
    return raw


def gdb(src, elf, dest, commands, required):
    with socket.socket() as probe:
        probe.bind(("127.0.0.1", 0))
        port = probe.getsockname()[1]
    endpoint = f"127.0.0.1:{port}"
    vm = ["bash", "tools/qemu.sh", elf, "-S", "-gdb", f"tcp:{endpoint}"]
    trace(src, vm)
    with (dest / "debug.uart").open("wb") as output, (dest / "debug-qemu.log").open("wb") as err:
        guest = subprocess.Popen(vm, cwd=src, env=env, stdin=subprocess.DEVNULL, stdout=output, stderr=err)
        try:
            time.sleep(0.7)
            assert guest.poll() is None
            args = ["timeout", "25", "gdb-multiarch", "-q", "-nx", "-batch", elf]
            for cmd in [f"target remote {endpoint}", *commands, "detach"]:
                args.extend(["-ex", cmd])
            run(src, args, dest / "gdb.log")
        finally:
            guest.terminate()
            guest.wait(timeout=5)
    transcript = (dest / "gdb.log").read_text()
    assert all(value in transcript for value in required), transcript
    return transcript


def change(path, replacements, patch, name):
    before = path.read_bytes().decode("utf-8")
    after = before
    for old, new in replacements:
        assert after.count(old) == 1, old
        after = after.replace(old, new)
    path.write_bytes(after.encode("utf-8"))
    patch.write_text("".join(difflib.unified_diff(before.splitlines(keepends=True), after.splitlines(keepends=True),
                                                  f"a/{name}", f"b/{name}")))
    return before


base = extract("03-qemu-labs")
old = extract("02-qemu-port")
original = extract("01-kp-source")
print(f"新建 Linux 实验目录 {root}", flush=True)
for name in ["01-kp-source", "02-qemu-port", "03-qemu-labs"]:
    file = resources / (name + ".zip")
    with (evidence / "source-sha256.txt").open("a") as data:
        print(hashlib.sha256(file.read_bytes()).hexdigest(), file.name, file=data)
with (evidence / "environment.txt").open("wb") as data:
    for cmd in [["uname", "-smr"], ["cat", "/etc/os-release"], ["cmake", "--version"], ["python3", "--version"],
                ["aarch64-linux-gnu-gcc", "--version"], ["aarch64-linux-gnu-ld", "--version"],
                ["qemu-system-aarch64", "--version"], ["gdb-multiarch", "--version"], ["dtc", "--version"]]:
        data.write(subprocess.check_output(cmd, env=env).splitlines()[0] + b"\n")

print("LAB1 基线、标记对照与 02 串口对照", flush=True)
l1 = evidence / "lab1"
for name, expected in [("default", "OS-L1"), ("marker", marker)]:
    dest = l1 / name
    main = base / "lab1/src/main.c"
    if name == "marker":
        original_text = change(main, [("OS-L1", marker)], l1 / "marker.patch", "lab1/src/main.c")
    elf = build(base, 1, "out/lab1", dest)
    assert f"AArch64 Bare Metal [{expected}]\r\n".encode() == uart(base, elf, dest)
    assert f"AArch64 Bare Metal [{expected}]" in (dest / "strings.txt").read_text()
    gdb(base, elf, dest, ["x/i $pc", "break main", "continue", "info registers pc sp",
                         "p/x &__os_sys_sp_end", "x/s &out_str"],
        ["Breakpoint 1, main", "0x40200000", expected])
    if name == "marker":
        main.write_bytes(original_text.encode("utf-8"))
dest = l1 / "qemu-port-02"
assert uart(old, build(old, 1, "out/lab1", dest), dest) == b"AArch64 Bare Metal\0"
for product in ["elf", "bin"]:
    pairs = [(l1 / case / "SHA256SUMS").read_text().splitlines() for case in ["default", "marker"]]
    assert next(line for line in pairs[0] if line.endswith(product)) != next(line for line in pairs[1] if line.endswith(product))

print("LAB2 格式与 511/512 字节对照", flush=True)
l2 = evidence / "lab2"
with (evidence / "lab2-byte-count.txt").open("w") as statistics:
    for length in (512, 511):
        dest = l2 / f"input-{length}"
        main = base / "lab2/src/main.c"
        if length == 511:
            original_text = change(main, [("i < 512", "i < 511"), ("sample[512] =", "sample[511] =")],
                                   l2 / "input-511.patch", "lab2/src/main.c")
        raw = uart(base, build(base, 2, "out/lab2", dest), dest)
        match = re.search(rb"(formats: [^\r\n]+\n\r)BEGIN>(A+)(<END rc=\d+\n\r)", raw)
        assert match and match[1] == b"formats: -7 42 2a OK\n\r" and len(match[2]) == 511
        assert match[3] == b"<END rc=0\n\r"
        print(f"input={length}, output={len(match[2])}, {match[1]!r}, {match[3]!r}", file=statistics)
        if length == 511:
            main.write_bytes(original_text.encode("utf-8"))

print("LAB4 两次异常的 GDB 与串口", flush=True)
l4 = evidence / "lab4/default"
elf = build(base, 4, "out/lab4", l4)
raw = uart(base, elf, l4)
assert raw.count(b"ESR=56000000 EC=15") == 2 and b"Unimplemented syscall." in raw
assert re.findall(rb"syscall number: (\d+)", raw) == [b"1", b"99"]
inspect = ["p/x excRegs->esr", "p/x excRegs->elr", "p/x excRegs->spsr",
           "p/x excRegs->xregs[22]", "p/x excRegs->xregs[30]", "x/s excRegs->xregs[30]"]
gdb(base, elf, l4, ["x/i $pc", "break OsExcHandleFromLowElEntry", "continue", *inspect,
                   "continue", *inspect],
    ["Breakpoint 1, OsExcHandleFromLowElEntry", "0x56000000", "0x40200174", "0x4020017c", "0x63"])

print("归档平台配置差异与验证全部源码", flush=True)
with (evidence / "kp-to-qemu.diff").open("w") as output:
    for lab in [1, 2, 4]:
        extra = ["bsp/print.c"] if lab != 1 else ["main.c"]
        for file in ["aarch64-kp.ld", "CMakeLists.txt", *extra]:
            p = f"lab{lab}/src/{file}"
            output.writelines(difflib.unified_diff((original / p).read_text().splitlines(keepends=True),
                                                  (base / p).read_text().splitlines(keepends=True),
                                                  f"01/{p}", f"03/{p}"))
with ZipFile(resources / "03-qemu-labs.zip") as archive:
    files = [entry for entry in archive.infolist() if not entry.is_dir()]
    assert all((root / entry.filename).read_bytes() == archive.read(entry) for entry in files)
(evidence / "source-verification.txt").write_text(f"{len(files)} original source files match after the isolated comparisons.\n")
print("LAB1/LAB2/LAB4 补充实验通过", flush=True)
