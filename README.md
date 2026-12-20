# CrossOver Trial Reset

[English](README.en.md) · 简体中文

一个适用于 macOS 的 Bash 脚本，用于重置 CrossOver 的 14 天试用期状态。

> **免责声明**：本项目仅供个人学习与研究用途，不提供任何绕过软件许可的承诺。使用即表示你同意遵守 CodeWeavers 的软件许可协议；因使用本脚本产生的任何后果由使用者自行承担。

## 文档导航

- [使用说明（English）](README.en.md)
- [故障排查](docs/TROUBLESHOOTING.md) / [Troubleshooting (English)](docs/TROUBLESHOOTING.en.md)
- [贡献指南与版本 Tag 规则](CONTRIBUTING.md)
- [变更日志](CHANGELOG.md) / [Changelog (English)](CHANGELOG.en.md)
- [安全说明](SECURITY.md)

## 功能与原理

脚本依次执行以下操作：

1. 在 `~/Applications/CrossOver.app` 与 `/Applications/CrossOver.app` 中定位 CrossOver。
2. 通过 AppleScript 优雅退出 CrossOver；必要时回退到 `killall` / `pkill -f`，最多等待 10 秒。
3. 将 plist 中的 `FirstRunDate` 与 `SULastCheckTime` 设置为当前 UTC 时间往前 3 小时（`date -u -v -3H`）。
4. 删除每个 Bottle 的 `system.reg` 中以 `[Software\CodeWeavers\CrossOver\cxoffice]` 开头的条目及其后 6 行。
5. 删除每个 Bottle 下的 `.update-timestamp` 文件。
6. 发送两条 macOS 通知，然后重新启动 CrossOver。

### plist 实际存放位置

CrossOver 26 起为沙盒应用，plist 不在传统的 `~/Library/Preferences/`，而在沙盒容器中。脚本按以下顺序探测，命中第一个存在的文件即写入：

| 优先级 | 路径 | 适用情况 |
| --- | --- | --- |
| 1 | `~/Library/Containers/com.codeweavers.CrossOver/Data/Library/Preferences/com.codeweavers.CrossOver.plist` | CrossOver 26+（沙盒，默认） |
| 2 | `~/Library/Preferences/com.codeweavers.CrossOver.plist` | 旧版非沙盒 CrossOver |

若两个路径都不存在，脚本会打印 `[WARNING] CrossOver plist not found in either sandboxed or non-sandboxed location...` 并跳过 plist 更新。这通常表示 CrossOver 尚未正常启动过，请先启动一次再运行脚本。

## 测试环境

| 项目 | 版本 |
| --- | --- |
| 操作系统 | macOS 26.5.2 |
| CrossOver | 26.2 |
| 结果 | 重置成功，可继续试用 |

> 以上为维护者在标注环境中的实测记录；其他 macOS / CrossOver 版本未逐一验证，欢迎通过 Issue 反馈。

## 快速开始

### 准备

- 完全退出 CrossOver（菜单栏 → CrossOver → 退出 CrossOver，或 `⌘Q`）。
- 确认脚本来源可信；运行前建议先阅读脚本内容。

### 方法一：终端下载运行（推荐）

```bash
curl -O https://raw.githubusercontent.com/blackjaxx/crossover-trial-fix/main/crossover-trial-reset.sh
chmod +x crossover-trial-reset.sh
./crossover-trial-reset.sh
```

> 文件保存在执行命令时所在的目录（默认是用户主目录 `~`）。

### 方法二：拖入终端运行（无需 chmod）

1. 在浏览器打开 `https://raw.githubusercontent.com/blackjaxx/crossover-trial-fix/main/crossover-trial-reset.sh` 并下载到“下载”文件夹；或在仓库页面点击 `crossover-trial-reset.sh` → **Raw** → 按 `⌘S` 保存。
2. 打开终端，输入 `bash `（注意末尾有一个空格）。
3. 从 Finder 将下载的脚本拖入终端窗口，按回车执行。

> 使用 `bash <文件路径>` 不要求脚本具备可执行权限。

### 预期输出

```
=== CrossOver Trial Reset Script ===
Started at: ...

[INFO] CrossOver path: /Applications/CrossOver.app
[INFO] Quitting CrossOver gracefully...
[INFO] CrossOver exited.
[INFO] Updating trial start date in: /Users/xxx/Library/Containers/com.codeweavers.CrossOver/Data/Library/Preferences/com.codeweavers.CrossOver.plist
[INFO] Cleaning system.reg entries from bottles...
  → Cleaned /Users/xxx/Library/Application Support/CrossOver/Bottles/.../system.reg
[INFO] Removing .update-timestamp files...
  → Deleted /Users/xxx/Library/Application Support/CrossOver/Bottles/.../.update-timestamp
[INFO] Launching CrossOver...
=== Done ===
```

若 CrossOver 未运行，会显示 `No running CrossOver processes found.`；若 plist 未找到，会显示对应的 `[WARNING]`。

### 验证

打开 CrossOver → 菜单栏 **CrossOver → 关于 CrossOver**，确认试用天数已恢复为 14 天。

## 进阶用法

> 定时/自启需要脚本位于固定路径且可执行。建议先执行：
>
> ```bash
> mv ~/Downloads/crossover-trial-reset.sh ~/crossover-trial-reset.sh
> chmod +x ~/crossover-trial-reset.sh
> ```

### 定时自动重置

使用 crontab 在每月 1 日、15 日 03:00 执行：

```bash
crontab -e
# 加入以下行
0 3 1,15 * * $HOME/crossover-trial-reset.sh
```

> 若定时任务未生效，请检查 cron 是否拥有足够权限，参见[故障排查](docs/TROUBLESHOOTING.md)。

### LaunchAgent 定时自启

创建 `~/Library/LaunchAgents/com.user.crossover-reset.plist`：

```xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN"
  "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>Label</key>
    <string>com.user.crossover-reset</string>
    <key>ProgramArguments</key>
    <array>
        <string>/Users/REPLACE_WITH_YOUR_USERNAME/crossover-trial-reset.sh</string>
    </array>
    <key>StartCalendarInterval</key>
    <dict>
        <key>Day</key>
        <integer>15</integer>
        <key>Hour</key>
        <integer>3</integer>
        <key>Minute</key>
        <integer>0</integer>
    </dict>
</dict>
</plist>
```

将 `REPLACE_WITH_YOUR_USERNAME` 替换为实际用户名，然后加载：

```bash
launchctl load ~/Library/LaunchAgents/com.user.crossover-reset.plist
```

停用：`launchctl unload ~/Library/LaunchAgents/com.user.crossover-reset.plist`。

## 故障排查

常见问题与处理方式见 [故障排查（中文）](docs/TROUBLESHOOTING.md) / [Troubleshooting (English)](docs/TROUBLESHOOTING.en.md)。提交 Issue 前请先查阅该文档。

## 项目结构

```
crossover-trial-fix/
├── .editorconfig                 # 编辑器与换行规范
├── .gitattributes                # 行尾与文本属性
├── .gitignore                    # 本地临时文件忽略规则
├── .github/
│   ├── ISSUE_TEMPLATE/           # Issue 表单模板
│   └── PULL_REQUEST_TEMPLATE.md  # PR 模板
├── docs/
│   ├── TROUBLESHOOTING.md        # 故障排查（中文）
│   └── TROUBLESHOOTING.en.md     # 故障排查（英文）
├── CHANGELOG.md / CHANGELOG.en.md
├── CONTRIBUTING.md               # 贡献指南与版本 Tag 规则
├── LICENSE                       # MIT
├── README.md / README.en.md
├── SECURITY.md                   # 安全反馈
└── crossover-trial-reset.sh      # 唯一可执行脚本（路径保持不变）
```

> 脚本保留在仓库根目录，确保历史下载链接与“拖入终端”的用法继续有效。

## 版本与 Tag

当前版本：`v0.2.0`。版本 tag 采用 `vMAJOR.MINOR.PATCH`（SemVer）格式，预发布使用 `vX.Y.Z-rc.N`。完整规则见 [CONTRIBUTING.md](CONTRIBUTING.md)。

## 贡献

欢迎提交 Issue 与 Pull Request，请先阅读 [CONTRIBUTING.md](CONTRIBUTING.md)。

## 许可证

[MIT License](LICENSE) © 2026 blackjaxx。
