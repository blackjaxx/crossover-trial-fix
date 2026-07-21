# CrossOver Trial Reset

一个 macOS 脚本，用于重置 CrossOver 的 14 天试用期。

## 原理

CrossOver 通过以下方式记录试用信息：

- **`com.codeweavers.CrossOver.plist`** — 存储 `FirstRunDate`（首次运行日期）和 `SULastCheckTime`
- **`system.reg`（各 Bottle 内）** — 注册表中记录 CrossOver 试用状态
- **`.update-timestamp`** — 各 Bottle 下的时间戳文件

脚本将上述文件中的日期回拨，从而重置试用倒计时。

## 使用方式

```bash
chmod +x crossover-trial-reset.sh
./crossover-trial-reset.sh
```

脚本会自动完成：

1. 杀掉运行中的 CrossOver 进程
2. 将 plist 中的日期回拨 3 小时
3. 清理各 Bottle 中的 system.reg 试用条目
4. 删除 .update-timestamp 文件
5. 自动启动 CrossOver

## 注意事项

- ⚠️ 请在关闭 CrossOver 后运行（脚本会强制结束进程）
- 每次试用用完可再次运行此脚本
- 建议搭配 `crontab` 定时执行，避免手动操作
- 仅适用于 macOS（CrossOver for Mac）

## 免责声明

此脚本仅供学习和研究用途。请遵守 CodeWeavers 的软件许可协议。
