# 安全说明 / Security Policy

本文件同时提供中文与英文说明，两部分内容一致。

---

## 中文

### 支持范围

仅最新发布的版本获得安全修复支持。当前版本：`v0.2.0`。

### 报告漏洞

请通过 GitHub 的私有漏洞报告入口提交：**Security → Report a vulnerability**（仓库 Security 标签页）。

- 不要在公开 Issue、讨论区或 PR 中披露未修复的漏洞细节。
- 请附上受影响版本、复现步骤、影响范围与建议修复方式。
- 维护者会在确认后尽快回复；请勿在修复发布前公开细节。

### 使用安全提示

- 脚本会修改 CrossOver 的 plist、Bottle 注册表与时间戳文件。运行前请自行备份重要数据。
- 请只从本项目官方仓库获取脚本，并核对内容后再运行。
- 脚本不上传任何数据；若你修改了脚本，请自行确认新增行为。
- 如果终端无法访问 `~/Library/Containers/`，可在系统设置中授予“完全磁盘访问权限”；请仅为你信任的程序授权。

---

## English

### Supported versions

Security fixes are provided for the latest released version only. Current version: `v0.2.0`.

### Reporting a vulnerability

Please use GitHub's private vulnerability reporting: **Security → Report a vulnerability** on the repository's Security tab.

- Do not disclose unfixed vulnerability details in public Issues, discussions, or pull requests.
- Include the affected version, reproduction steps, impact, and a suggested fix.
- Maintainers will respond as soon as possible after confirming the report; please keep details private until a fix is released.

### Usage safety notes

- The script modifies CrossOver's plist, Bottle registry, and timestamp files. Back up important data before running it.
- Obtain the script only from this project's official repository and review it before execution.
- The script does not upload data; if you modify it, verify any new behavior yourself.
- If Terminal cannot access `~/Library/Containers/`, grant Full Disk Access in System Settings — only to apps you trust.
