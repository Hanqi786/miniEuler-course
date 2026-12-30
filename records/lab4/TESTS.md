# lab4 测试记录（TESTS）

## 1. 共同测试条件

- 源码版本为 `03-qemu-labs.zip` 原包，复跑后逐字节核对源码一致。
- 测试轮次为 2026-12-30 的 WSL Linux 文件系统基线。公共环境见[复现说明](../../03-基线复现.md)。
- 在 03 根目录执行 `python3 tools/check.py` 和 `DEBUGINFOD_URLS= bash tools/debug.sh`。串口记录两次 SVC，GDB 自动脚本在第一次 `OsExcHandleFromLowElEntry` 停下。

## 2. 测试用例总表

| 编号 | 类型 | 代码版本 | 输入或操作 | 预期结果 | 实际结果 | 结论 | 原始日志 | 关联改动 |
|---|---|---|---|---|---|---|---|---|
| L4-T01 | 系统调用基线 | 03 原包 | 依次执行两个 `svc #0`，调用号为 1 和 99 | 两次异常的 EC 为 `0x15`，已知调用打印字符串，未知调用提示未实现 | 两次 ESR 均为 `0x56000000`，EC 均为 `0x15`，ELR 分别为 `0x40200174`、`0x4020017c`。调用 1 输出 `Hello, my first system call!`，调用 99 输出 `Unimplemented syscall.` | 通过 | [串口](logs/L4-T01-serial.uart)、[反汇编](logs/L4-T01-asm.txt) | 无 |
| L4-T02 | 调试 | 03 原包 | 第一次进入 EL1 的处理函数时读取保存现场 | ESR 对应 SVC，x8 为 1，x0 指向调用参数字符串 | GDB 命中 `OsExcHandleFromLowElEntry`，`xregs[22]=1`，`xregs[30]=0x402047c8`，该地址读出目标字符串 | 通过 | [GDB](logs/L4-T02-gdb.log) | 无 |
| L4-T03 | 双断点复查 | 03 原包 | 同一 ELF 连续两次停在处理函数，读取 ESR、ELR、SPSR、x8 和 x0 | 分别命中调用号 1 和 99，并返回相应 SVC 的下一条指令 | ESR 均为 `0x56000000`，SPSR 均为 0，x8 分别为 `0x1` 和 `0x63`，ELR 为 `0x40200174` 和 `0x4020017c`，x0 均指向实测字符串 `0x402047c8` | 通过 | [两次 GDB](../../evidence/member-a/lab4/default/gdb.log)、[同一 ELF 的串口](../../evidence/member-a/lab4/default/serial.uart) | 无 |

## 3. 观察说明

两条 SVC 位于 `0x40200170` 和 `0x40200178`。两次 GDB 都已命中，ELR 和串口互相印证。见报告图 [S04](../../report-A/images/S04.png)。
