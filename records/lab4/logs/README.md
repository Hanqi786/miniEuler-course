# lab4 原始日志索引（logs/）

本目录的日志来自 [2026-12-30 正式基线归档](../../../03-baseline-evidence/linux-run/)，按测试号复制，文件内容与原件一致。完整命令和环境见[基线复现说明](../../../03-基线复现.md)及[测试记录](../TESTS.md)。

| 文件 | 对应测试 | 源码版本 | 记录内容 |
|---|---|---|---|
| [L4-T01-build.log](L4-T01-build.log) | L4-T01 | 03 原包 | 自动检查的构建输出 |
| [L4-T01-serial.uart](L4-T01-serial.uart) | L4-T01 | 03 原包 | 两次 SVC 的 QEMU 串口字节 |
| [L4-T01-asm.txt](L4-T01-asm.txt) | L4-T01 | 03 原包 | 两条 SVC 指令及各自下一条指令 |
| [L4-T01-SHA256SUMS](L4-T01-SHA256SUMS) | L4-T01 | 03 原包 | 自动构建的 ELF 和 BIN 哈希 |
| [L4-T02-gdb.log](L4-T02-gdb.log) | L4-T02 | 03 原包 | 首次 SVC 的自动 GDB 断点日志 |

## 补充实验归档

| 测试编号 | 文件 | 内容 |
|---|---|---|
| L4-T03 | [gdb.log](../../../evidence/member-a/lab4/default/gdb.log) | 同一 ELF 的两次断点 |
| L4-T03 | [asm.txt](../../../evidence/member-a/lab4/default/asm.txt) | 同一 ELF 的 SVC 反汇编 |
| L4-T03 | [serial.uart](../../../evidence/member-a/lab4/default/serial.uart) | 同一 ELF 的非调试串口 |
