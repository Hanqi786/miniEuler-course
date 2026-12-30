# lab10 原始日志索引（logs/）

本目录保存真实构建、QEMU 运行和 GDB 调试等**文本原始输出**；截图单独保存并在 `TESTS.md` 引用。

## 统一文件名

- `configure.log`：CMake 配置输出。
- `build.log`：交叉编译与链接输出。
- `L10-T01-qemu.log`：测试 `L10-T01` 的串口/运行输出。
- `L10-T01-gdb.log`：该测试的 GDB 调试记录（如果有）。
- 同一测试重复运行时，可命名为 `L10-T01-run02-qemu.log`，避免覆盖旧证据。

## 日志对应关系

| 文件名 | 测试编号 | 代码版本/标记 | 实际命令/记录方式 | 结果与说明 |
|---|---|---|---|---|
| `L10-T01-qemu.log` | L10-T01 | 待填写 | 待填写 | 未生成 / 待填写 |

## 保存注意事项

1. 建构日志示例（在 `lab10/` 内执行）：

   ```bash
   mkdir -p logs
   set -o pipefail
   cmake -S src -B build 2>&1 | tee logs/configure.log
   cmake --build build --verbose 2>&1 | tee logs/build.log
   ```

2. QEMU 串口输出能否通过 `tee` 记录，取决于实际串口后端和运行方式。使用终端、`-serial` 等参数时应记录**实际命令和后端配置**，不要直接套用未经测试的命令。
3. 保留失败日志和修复后的回归日志；不要裁掉原始报错。包含密码、令牌等敏感信息时先脱敏再分享。
4. 日志应能对应到 `TESTS.md` 的测试编号，以及 `CHANGELOG.md` 的改动编号。
