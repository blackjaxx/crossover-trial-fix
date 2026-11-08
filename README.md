# CrossOver Trial Reset

一个 macOS 脚本，用于重置 CrossOver 的 14 天试用期。

## ✅ 测试环境

| 项目 | 版本 |
|------|------|
| 操作系统 | macOS 26.5.2 |
| CrossOver | 26.2 |
| 测试结果 | ✅ 重置成功，可继续试用 |

## 原理

CrossOver 通过以下方式记录试用信息：

- **`com.codeweavers.CrossOver.plist`** — 存储 `FirstRunDate`（首次运行日期）和 `SULastCheckTime`
- **`system.reg`（各 Bottle 内）** — 注册表中记录 CrossOver 试用状态
- **`.update-timestamp`** — 各 Bottle 下的时间戳文件

脚本将上述文件中的日期回拨，从而重置试用倒计时。

### plist 实际存放位置

CrossOver 26 起是 **sandboxed 应用**，`com.codeweavers.CrossOver.plist` 不在传统的 `~/Library/Preferences/`，而在沙盒容器里：

| 路径 | 适用情况 |
|------|----------|
| `~/Library/Containers/com.codeweavers.CrossOver/Data/Library/Preferences/com.codeweavers.CrossOver.plist` | **CrossOver 26+（默认）** |
| `~/Library/Preferences/com.codeweavers.CrossOver.plist` | 旧版非沙盒 CrossOver |

脚本会按上表顺序自动探测，找到第一个存在的就改它。运行后日志里会打印实际改的路径：

```
[INFO] Updating trial start date in: /Users/xxx/Library/Containers/com.codeweavers.CrossOver/Data/Library/Preferences/com.codeweavers.CrossOver.plist
```

如果只看到 `[WARNING] CrossOver plist not found in either ...`，说明你这台机器上 CrossOver 还没跑过、plist 还没生成——先正常启动一次 CrossOver 再跑脚本。

## 使用教程

### 方法一：终端下载运行（推荐）

适合习惯用命令行的用户。

#### 第一步：下载脚本

打开终端（在"启动台"→"其他"→"终端"），执行以下命令下载脚本：

```bash
curl -O https://raw.githubusercontent.com/blackjaxx/crossover-trial-fix/main/crossover-trial-reset.sh
```

> 💡 下载后会保存在你当前所在的目录（默认是你的用户主文件夹 `~`）。

#### 第二步：添加执行权限

```bash
chmod +x crossover-trial-reset.sh
```

#### 第三步：关闭 CrossOver

如果 CrossOver 正在运行，请先完全退出它（菜单栏 → CrossOver → 退出 CrossOver，或快捷键 `⌘Q`）。

#### 第四步：运行脚本

```bash
./crossover-trial-reset.sh
```

---

### 方法二：拖入终端运行（更简单）

适合不想敲命令的用户。

#### 第一步：下载脚本

在浏览器中打开以下链接，脚本会自动下载到你的"下载"文件夹：

👉 https://raw.githubusercontent.com/blackjaxx/crossover-trial-fix/main/crossover-trial-reset.sh

或点击仓库页面中的 `crossover-trial-reset.sh` 文件 → 右上角 **Raw** 按钮 → 按 `⌘S` 保存到本地。

#### 第二步：添加执行权限并运行

**方式 A（两步走）：**

1. 打开终端（在"启动台"→"其他"→"终端"）
2. 在终端中输入 `chmod +x `（注意最后有一个空格）
3. 从 Finder 中将下载的 `crossover-trial-reset.sh` 文件拖入终端窗口（会自动补全文件路径）
4. 按回车执行
5. 再输入 `./crossover-trial-reset.sh` 按回车运行

**方式 B（一步到位）：**

直接把脚本文件从 Finder 拖入终端窗口，按回车即可执行。

> 💡 拖入终端时，终端会自动填入文件的完整路径，无需手动输入任何命令。

#### 第三步：关闭 CrossOver

如果 CrossOver 正在运行，请先完全退出它。

---

### 脚本执行过程（两种方法通用）

运行后终端会输出以下信息（无需任何操作，自动完成）：

```
=== CrossOver Trial Reset Script ===
Started at: 2026-08-15 ...

[INFO] CrossOver path: /Applications/CrossOver.app
[INFO] Quitting CrossOver gracefully...
[INFO] CrossOver exited.    # 若没在跑则显示 "No running CrossOver processes found."
[INFO] Updating trial start date in: /Users/xxx/Library/Containers/com.codeweavers.CrossOver/Data/Library/Preferences/com.codeweavers.CrossOver.plist
[INFO] Cleaning system.reg entries from bottles...
  → Cleaned /Users/xxx/Library/Application Support/CrossOver/Bottles/.../system.reg
[INFO] Removing .update-timestamp files...
  → Deleted /Users/xxx/Library/Application Support/CrossOver/Bottles/.../.update-timestamp
[INFO] Launching CrossOver...
=== Done ===
```

运行结束后 CrossOver 会自动启动，此时试用期已重置。

### 验证

打开 CrossOver，查看菜单栏 → **CrossOver → 关于 CrossOver**，应该能看到试用天数已恢复为 14 天。

## 进阶用法

> 下面的定时/自启都需要脚本存放在**固定路径**且**可执行**。建议放到 `~/crossover-trial-reset.sh`：
>
> ```bash
> mv ~/Downloads/crossover-trial-reset.sh ~/crossover-trial-reset.sh
> chmod +x ~/crossover-trial-reset.sh
> ```

### 定时自动重置（推荐）

如果你不想每次手动运行，可以用 crontab 设置定时任务，每 14 天自动执行一次：

```bash
# 编辑 crontab
crontab -e
```

添加以下行（每月 1 日和 15 日凌晨 3 点自动重置）：

```
0 3 1,15 * * $HOME/crossover-trial-reset.sh
```

### 放到 LaunchAgent 开机自启

创建文件 `~/Library/LaunchAgents/com.user.crossover-reset.plist`，填入以下内容：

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
        <string>/Users/你的用户名/crossover-trial-reset.sh</string>
        <!-- 把 你的用户名 改成实际用户名；或用 $HOME 写完整路径 /Users/baigeer/crossover-trial-reset.sh -->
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

然后加载：

```bash
launchctl load ~/Library/LaunchAgents/com.user.crossover-reset.plist
```

## 注意事项

- ⚠️ **运行前请关闭 CrossOver**（脚本会强制结束进程，未保存的数据可能丢失）
- 每次 14 天试用到期后，再次运行此脚本即可
- 仅适用于 macOS（CrossOver for Mac）
- 脚本不会影响你已安装的 Bottle 和 Windows 软件

## 免责声明

此脚本仅供学习和研究用途。请遵守 CodeWeavers 的软件许可协议。

本项目采用 [MIT License](LICENSE) 开源发布。
