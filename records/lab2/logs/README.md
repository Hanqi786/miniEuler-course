# lab2 原始日志索引（logs/）

本目录的日志来自 [2026-12-30 正式基线归档](../../../03-baseline-evidence/linux-run/)，按测试号复制，文件内容与原件一致。完整命令和环境见[基线复现说明](../../../03-基线复现.md)及[测试记录](../TESTS.md)。

| 文件 | 对应测试 | 源码版本 | 记录内容 |
|---|---|---|---|
| [L2-T01-build.log](L2-T01-build.log) | L2-T01、L2-T02 | 03 原包 | 自动检查的构建输出 |
| [L2-T01-serial.uart](L2-T01-serial.uart) | L2-T01、L2-T02 | 03 原包 | T01、T02 共用的同一轮 QEMU 串口字节 |
| [L2-T01-SHA256SUMS](L2-T01-SHA256SUMS) | L2-T01、L2-T02 | 03 原包 | T01、T02 共用的 ELF 和 BIN 哈希 |

## 补充实验归档

| 测试编号 | 文件 | 内容 |
|---|---|---|
| L2-T02/T03 | [lab2-byte-count.txt](../../../evidence/member-a/lab2-byte-count.txt) | 两组串口字节统计 |
| L2-T03 | [serial.uart](../../../evidence/member-a/lab2/input-511/serial.uart) | 511 组原始串口 |
| L2-T03 | [build.log](../../../evidence/member-a/lab2/input-511/build.log) | 511 组实际构建 |
