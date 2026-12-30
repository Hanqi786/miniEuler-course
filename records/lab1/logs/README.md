# lab1 原始日志索引（logs/）

本目录的日志来自 [2026-12-30 正式基线归档](../../../03-baseline-evidence/linux-run/)，按测试号复制，文件内容与原件一致。完整命令和环境见[基线复现说明](../../../03-基线复现.md)及[测试记录](../TESTS.md)。

| 文件 | 对应测试 | 源码版本 | 记录内容 |
|---|---|---|---|
| [L1-T01-build.log](L1-T01-build.log) | L1-T01 | 03 原包 | CMake 详细构建输出 |
| [L1-T01-elf.txt](L1-T01-elf.txt) | L1-T01 | 03 原包 | 手工构建的 ELF 头和段表 |
| [L1-T01-serial.uart](L1-T01-serial.uart) | L1-T01 | 03 原包 | 手工 QEMU 串口字节 |
| [L1-T01-SHA256SUMS](L1-T01-SHA256SUMS) | L1-T01 | 03 原包 | 手工 ELF 和 BIN 哈希 |
| [L1-T02-build.log](L1-T02-build.log) | L1-T02 | 03 原包 | 自动检查的构建输出 |
| [L1-T02-serial.uart](L1-T02-serial.uart) | L1-T02 | 03 原包 | 自动检查的 QEMU 串口字节 |
| [L1-T02-SHA256SUMS](L1-T02-SHA256SUMS) | L1-T02 | 03 原包 | 自动构建的 ELF 和 BIN 哈希 |
| [L1-T03-gdb.log](L1-T03-gdb.log) | L1-T03 | 03 原包 | 自动 GDB 断点日志 |

## 补充实验归档

| 测试编号 | 文件 | 内容 |
|---|---|---|
| L1-T04 | [serial.uart](../../../evidence/member-a/lab1/marker/serial.uart) | 临时标记对照串口 |
| L1-T04 | [gdb.log](../../../evidence/member-a/lab1/marker/gdb.log) | 临时标记断点 |
| L1-T04 | [SHA256SUMS](../../../evidence/member-a/lab1/marker/SHA256SUMS) | 临时标记产物校验值 |
| L1-T04 | [SHA256SUMS](../../../evidence/member-a/lab1/default/SHA256SUMS) | 同目录基准产物校验值 |
| L1-T05 | [serial.uart](../../../evidence/member-a/lab1/qemu-port-02/serial.uart) | 02 原始串口 |
