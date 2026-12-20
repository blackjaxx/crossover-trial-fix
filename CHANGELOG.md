# 变更日志

[English](CHANGELOG.en.md) · 简体中文

本文件遵循 [Keep a Changelog](https://keepachangelog.com/zh-CN/1.1.0/) 约定，版本号遵循 [Semantic Versioning](https://semver.org/lang/zh-CN/)。历史条目依据 Git 提交与 Release 记录整理。

## [Unreleased]

### 新增

- 中英文双语 README（`README.md` / `README.en.md`）与双语故障排查文档。
- `CONTRIBUTING.md`：贡献流程、提交规范与版本 Tag 命名规则。
- `SECURITY.md`、Issue 表单模板、PR 模板。
- `.editorconfig`、`.gitattributes`、`.gitignore` 等基础配置文件。
- 本变更日志的中英文版本。

### 变更

- 统一文档命名与目录结构；脚本仍保留在仓库根目录，下载链接不变。
- 修正“拖入终端运行”说明：使用 `bash <文件路径>`，无需可执行权限。
- LaunchAgent 示例中的用户名改为通用占位符。

### 修复

- 无脚本行为变更（脚本内容保持原样）。

## [0.2.0] - 2026-08-15

### 修复

- 修正启动路径拼接错误：`open -a` 曾产生嵌套的 `CrossOver.app/CrossOver.app`（`NSCocoaErrorDomain 260`）；现在先探测 `.app` 再直接传路径。
- 探测 CrossOver 26+ 的沙盒 plist 路径，回退到旧版非沙盒路径，避免静默跳过更新。
- 用 AppleScript 优雅退出替代 `pkill -9 CrossOver`，带 `killall` / `pkill -f` 兜底，并等待进程退出（最长 10 秒）。
- `plutil` 写入失败改为退出码 1，不再只打印警告。
- Bottle 遍历加入 `shopt -s nullglob`，避免空目录时 glob 字面量问题。

### 变更

- 启动 CrossOver 失败时退出并打印真实路径；错误信息输出到 stderr。

### 文档

- 新增“plist 实际存放位置”说明与沙盒路径表格。
- 更新示例日志与定时任务的稳定路径说明。

## 早期记录（未打 tag）

- 2026-11-08：新增 MIT License 并在 README 中链接。
- 2026-07-21：初版脚本、README 使用教程与若干文档修订。
