# A 的报告材料

本目录用于合并到老师提供的 Overleaf 报告模板。组员继续按模板使用 XeLaTeX。

1. 把 [member-a-implementation.tex](sections/member-a-implementation.tex) 的内容替换进 `sections/04-implementation.tex`，范围从 LAB1 第一节起到 LAB5 第一节之前。保留文件开头的 `\chapter{系统实现过程}`。
2. 把 [member-a-problems.tex](sections/member-a-problems.tex) 合入问题解决章的相应位置。其中有环境排查和平台适配分析，可按最终报告结构一起编排。
3. 将 `images/S00.png`、`S01.png`、`S02.png`、`S04.png` 复制到 Overleaf 的 `images/` 目录。四张图均为重新运行时直接截取的 WSL Ubuntu 终端窗口。对应的[终端文本与串口原始字节](../evidence/member-a-terminal/README.md)一并保留。
4. 核对正式组号。LAB1 对照图中使用的是临时标记 `OS-TEAM-A`，正文如实说明了这一点。需要展示正式组号时，按[补充实验复现方式](../交接说明.md)传入实际标记并替换相关图与日志。

| 图 | 内容 |
| --- | --- |
| [S00](images/S00.png) | 环境、课程包 SHA-256、构建及 ELF 架构、入口和 LOAD 段 |
| [S01](images/S01.png) | 默认标记、临时标记、入口、栈指针、两份产物的校验值与 02 版串口字节 |
| [S02](images/S02.png) | 四种格式、两组长度及返回值 |
| [S04](images/S04.png) | 两次 GDB 断点、串口响应及 SVC 反汇编 |

环境统一与复现使用 S00 展示运行环境、03 源码校验、实际构建和 ELF 头。依赖安装、解压和全套检查步骤保留在[基线复现说明](../03-基线复现.md)，对应详细输出可从归档复核。
