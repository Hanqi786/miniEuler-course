# A 的终端截图原始记录

本次在 WSL2 Ubuntu 24.04.4 中从老师的 03 和 02 压缩包新建实验副本。各图直接抓取运行构建、QEMU 或 GDB 命令的 xterm 窗口。截图使用的实际命令、显示文本和串口原始字节在本目录保存。

| 报告图 | 对应记录 | 运行条件 |
| --- | --- | --- |
| [S00](../../report-A/images/S00.png) | [终端文本](logs/S00-terminal.txt)、[CMake 配置](logs/S00-configure.txt)、[构建输出](logs/S00-build.txt)、[ELF 头](logs/S00-elf.txt) | 03 原包，LAB1 默认配置 |
| [S01](../../report-A/images/S01.png) | [终端文本](logs/S01-terminal.txt)、[默认串口](logs/S01-default.uart)、[对照串口](logs/S01-marker.uart)、[02 串口](logs/S01-02.uart)、[GDB](logs/S01-gdb.txt) | 03 版以 `OS-L1` 为默认标记，以 `OS-TEAM-A` 为临时标记。02 版用默认代码 |
| [S02](../../report-A/images/S02.png) | [终端文本与字节统计](logs/S02-terminal.txt)、[512 输入串口](logs/S02-512.uart)、[511 输入串口](logs/S02-511.uart) | 03 版，输入 512 或 511 个 ASCII A |
| [S04](../../report-A/images/S04.png) | [终端文本](logs/S04-terminal.txt)、[两次 GDB 断点](logs/S04-gdb.txt)、[串口](logs/S04-serial.uart)、[反汇编](logs/S04-asm.txt) | 03 版，同一 ELF，调用号 1 和 99 |

[对照构建日志](logs/build-variants.txt)及[抓图脚本](capture_member_a.sh)可用于复核。截图轮次使用新的构建路径，ELF 中的调试路径可能使其校验值与第一轮不同。
