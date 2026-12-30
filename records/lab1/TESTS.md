# lab1 测试记录（TESTS）

## 1. 共同测试条件

- 源码版本为 `03-qemu-labs.zip` 原包，复跑后逐字节核对源码一致。
- 测试轮次为 2026-12-30 的 WSL Linux 文件系统基线。公共环境见[复现说明](../../03-基线复现.md)。
- 手工从 03 根目录运行 `cmake -S lab1/src -B out/manual1` 和 `cmake --build out/manual1 --parallel 4 --verbose`，用 `aarch64-linux-gnu-readelf -h -lW out/manual1/miniEuler.elf` 读 ELF。用 `timeout 3s bash tools/qemu.sh out/manual1/miniEuler.elf` 保存串口，QEMU 到时退出。全套自动检查用 `python3 tools/check.py`，随后运行 `DEBUGINFOD_URLS= bash tools/debug.sh`。

## 2. 测试用例总表

| 编号 | 类型 | 代码版本 | 输入或操作 | 预期结果 | 实际结果 | 结论 | 原始日志 | 关联改动 |
|---|---|---|---|---|---|---|---|---|
| L1-T01 | 手工基线 | 03 原包 | 构建 LAB1，查看 ELF 并启动默认镜像 | AArch64 ELF，入口 `0x40200000`，无 `INTERP`，输出默认横幅 | 入口和架构符合预期，串口显示 `AArch64 Bare Metal [OS-L1]`，末尾 `0d 0a` | 通过 | [ELF](logs/L1-T01-elf.txt)、[串口](logs/L1-T01-serial.uart) | 无 |
| L1-T02 | 自动基线 | 03 原包 | 运行全套检查的 LAB1 用例 | 串口只含默认横幅和 CR LF | 字节精确匹配，末尾为 `0d 0a` | 通过 | [串口](logs/L1-T02-serial.uart)、[产物哈希](logs/L1-T02-SHA256SUMS) | 无 |
| L1-T03 | 调试 | 03 原包 | 对 LAB1 自动构建的 ELF 运行 GDB 脚本 | 入口先读取 `CurrentEL`，在 `main` 命中，SP 与栈顶一致且 16 字节对齐 | 入口 `0x40200000`，首条指令 `mrs x6, currentel`。`main` 处 PC=`0x402000d8`，SP 和栈顶均为 `0x40220140` | 通过 | [GDB](logs/L1-T03-gdb.log) | 无 |
| L1-T04 | 标记对照 | 03 独立对照版 | 用临时标记 `OS-TEAM-A` 替换 `OS-L1`，在同一路径重建 | 比较入口、栈顶、串口与两种产物哈希 | ELF 入口、main 的 PC、SP 和栈顶均相同，strings 和串口均显示新标记，ELF 与 BIN 的哈希各自变化 | 通过 | [标记对照目录](../../evidence/member-a/lab1/marker/) | L1-C01 |
| L1-T05 | 02 / 03 对照 | 02 移植版与 03 原包 | 同一机型使用各自默认 LAB1 源码启动 | 02 尾部为 NUL，03 尾部为 CR LF | 实测 02 末尾 `00`，03 末尾 `0d 0a` | 通过 | [02 原始串口](../../evidence/member-a/lab1/qemu-port-02/serial.uart)、[03 原始串口](../../evidence/member-a/lab1/default/serial.uart) | 无 |

## 3. 观察说明

标记对照在同一个实验副本及构建路径上完成。校验值、ELF 内字符串及串口原始字节保存在补充归档。报告见 [S00](../../report-A/images/S00.png) 和 [S01](../../report-A/images/S01.png)。`OS-TEAM-A` 是临时测试标记，正式组号由小组最终填写。
