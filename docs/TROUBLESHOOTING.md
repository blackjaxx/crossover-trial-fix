# 故障排查

[English](TROUBLESHOOTING.en.md) · 简体中文

本文覆盖脚本的常见报错与处理方式。所有命令均在 macOS 终端中执行。

## `[ERROR] Could not locate CrossOver.app`

脚本只探测 `~/Applications/CrossOver.app` 和 `/Applications/CrossOver.app`。

- 确认 CrossOver 已安装在这两个位置之一；若安装在其他目录，请移动到 `/Applications/`。
- 可用以下命令确认：

```bash
ls -ld /Applications/CrossOver.app "$HOME/Applications/CrossOver.app"
```

## `[WARNING] CrossOver plist not found in either sandboxed or non-sandboxed location...`

两个候选路径都不存在，脚本会跳过 plist 更新。

- 先正常启动一次 CrossOver，让其生成 plist，再运行脚本。
- 检查实际文件：

```bash
ls -l "$HOME/Library/Containers/com.codeweavers.CrossOver/Data/Library/Preferences/com.codeweavers.CrossOver.plist"
ls -l "$HOME/Library/Preferences/com.codeweavers.CrossOver.plist"
```

- 若使用 CrossOver 26+，应优先看到沙盒容器路径；若只有旧版非沙盒路径，脚本也会写入该路径。

## `[ERROR] Failed to update FirstRunDate` / `SULastCheckTime`

`plutil` 写入失败时脚本会以退出码 1 终止，避免“看似成功但未生效”。

- 确认 CrossOver 已完全退出。
- 检查 plist 格式：`plutil -lint <plist 路径>`。
- 检查文件权限：当前用户需要对该文件有写权限。
- macOS 的隐私保护可能拦截终端访问 `~/Library/Containers/`。请在 **系统设置 → 隐私与安全性 → 完全磁盘访问权限** 中为终端（或你使用的终端程序）开启权限，然后重新运行脚本。

## `[WARNING] CrossOver still running after 10s; continuing anyway.`

脚本已尝试 AppleScript 退出并等待最多 10 秒，但仍有进程存活。

- 在“活动监视器”中搜索 CrossOver，手动退出残留进程。
- 也可执行 `killall CrossOver` 后重新运行脚本。
- 该警告不会中断脚本，但建议退出干净后再试，以确保注册表与时间戳清理生效。

## `[ERROR] Failed to launch CrossOver at ...`

- 确认 `.app` 路径真实存在且可打开：双击该应用，或执行 `open -a /Applications/CrossOver.app`。
- 确保脚本没有传入 `/Contents/MacOS` 拼接路径；当前版本直接使用探测到的 `.app` 路径。
- 若从下载目录运行，确认文件未被系统隔离属性阻断：`xattr -d com.apple.quarantine <脚本路径>`（仅在确认来源可信时执行）。

## 试用天数没有恢复

- 打开 **CrossOver → 关于 CrossOver** 确认显示的天数；部分版本需要重启应用后才刷新。
- 检查运行日志中 plist 路径、`system.reg` 与 `.update-timestamp` 的处理结果。
- 确认你的 CrossOver 版本与[测试环境](../README.md#测试环境)的差异；不同版本可能改变存储位置。
- 若问题持续，请按下方清单提交 Issue。

## crontab 或 LaunchAgent 没有执行

- 脚本必须使用绝对路径，且具备可执行权限（`chmod +x`）。
- 在 crontab 中使用 `$HOME/crossover-trial-reset.sh` 时，确认 `HOME` 与预期一致；不确定时写完整路径。
- LaunchAgent 的 `ProgramArguments` 中不要保留 `REPLACE_WITH_YOUR_USERNAME` 占位符。
- 检查加载状态：`launchctl list | grep com.user.crossover-reset`。
- cron / launchd 同样可能受“完全磁盘访问权限”限制，请按上文为对应进程授权。

## 提交 Issue 前请准备

- macOS 版本、CrossOver 版本、脚本来源与版本 tag（例如 `v0.2.0`）。
- 完整终端输出；请自行遮盖用户名、绝对路径等敏感信息。
- 复现步骤与预期结果。

模板会自动收集以上信息：[Bug 报告](https://github.com/blackjaxx/crossover-trial-fix/issues/new?template=bug_report.yml)。
