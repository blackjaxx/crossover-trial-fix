# CrossOver Trial Reset

简体中文 · [English](README.en.md)

A macOS Bash script that resets the 14-day trial state of CrossOver.

> **Disclaimer**: This project is for personal study and research only. It does not provide any way to bypass software licensing. By using it, you agree to comply with CodeWeavers' software license agreement. You are solely responsible for any consequences of running the script.

## Documentation

- [中文使用说明](README.md)
- [Troubleshooting](docs/TROUBLESHOOTING.en.md) / [故障排查（中文）](docs/TROUBLESHOOTING.md)
- [Contributing guide and version tag rules](CONTRIBUTING.md)
- [Changelog](CHANGELOG.en.md) / [变更日志（中文）](CHANGELOG.md)
- [Security policy](SECURITY.md)

## How it works

The script performs these steps in order:

1. Locate CrossOver at `~/Applications/CrossOver.app` or `/Applications/CrossOver.app`.
2. Quit CrossOver gracefully via AppleScript, falling back to `killall` / `pkill -f`, waiting up to 10 seconds.
3. Set `FirstRunDate` and `SULastCheckTime` in the plist to the current UTC time minus 3 hours (`date -u -v -3H`).
4. Delete each registry entry in every Bottle's `system.reg` that starts with `[Software\CodeWeavers\CrossOver\cxoffice]` along with the following 6 lines.
5. Delete the `.update-timestamp` file in every Bottle.
6. Send two macOS notifications, then relaunch CrossOver.

### Actual plist location

Since CrossOver 26 the app is sandboxed, so the plist is no longer in the traditional `~/Library/Preferences/`. The script probes the following paths in order and writes to the first one that exists:

| Priority | Path | Applies to |
| --- | --- | --- |
| 1 | `~/Library/Containers/com.codeweavers.CrossOver/Data/Library/Preferences/com.codeweavers.CrossOver.plist` | CrossOver 26+ (sandboxed, default) |
| 2 | `~/Library/Preferences/com.codeweavers.CrossOver.plist` | Older non-sandboxed CrossOver |

If neither path exists, the script prints `[WARNING] CrossOver plist not found in either sandboxed or non-sandboxed location...` and skips the plist update. This usually means CrossOver has not been launched yet; launch it once and then run the script again.

## Tested environment

| Item | Version |
| --- | --- |
| Operating system | macOS 26.5.2 |
| CrossOver | 26.2 |
| Result | Reset succeeded; the trial remains usable |

> This is a real-world test record from the maintainer on the environment above. Other macOS / CrossOver versions have not been verified individually; please report your results via an Issue.

## Quick start

### Before you begin

- Quit CrossOver completely (menu bar → CrossOver → Quit CrossOver, or `⌘Q`).
- Make sure you trust the source of the script; reading it before running is recommended.

### Method 1: download and run in Terminal (recommended)

```bash
curl -O https://raw.githubusercontent.com/blackjaxx/crossover-trial-fix/main/crossover-trial-reset.sh
chmod +x crossover-trial-reset.sh
./crossover-trial-reset.sh
```

> The file is saved in the directory where you run the command (your home directory `~` by default).

### Method 2: drag into Terminal (no chmod needed)

1. Open `https://raw.githubusercontent.com/blackjaxx/crossover-trial-fix/main/crossover-trial-reset.sh` in a browser and save it to Downloads; or open the file in the repository, click **Raw**, then press `⌘S`.
2. Open Terminal and type `bash ` (note the trailing space).
3. Drag the downloaded script from Finder into the Terminal window and press Return.

> Running `bash <path>` does not require the script to be executable.

### Expected output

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

If CrossOver is not running, you will see `No running CrossOver processes found.`; if the plist is missing, the corresponding `[WARNING]` is printed.

### Verify

Open CrossOver → menu bar **CrossOver → About CrossOver** and confirm the trial days are back to 14.

## Advanced usage

> Scheduled or automatic runs require a stable path and executable permission. It is recommended to run:
>
> ```bash
> mv ~/Downloads/crossover-trial-reset.sh ~/crossover-trial-reset.sh
> chmod +x ~/crossover-trial-reset.sh
> ```

### Schedule with crontab

Run at 03:00 on the 1st and 15th of every month:

```bash
crontab -e
# add the following line
0 3 1,15 * * $HOME/crossover-trial-reset.sh
```

> If the scheduled job does not run, check whether cron has sufficient permissions; see [Troubleshooting](docs/TROUBLESHOOTING.en.md).

### Schedule with a LaunchAgent

Create `~/Library/LaunchAgents/com.user.crossover-reset.plist`:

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

Replace `REPLACE_WITH_YOUR_USERNAME` with your actual username, then load it:

```bash
launchctl load ~/Library/LaunchAgents/com.user.crossover-reset.plist
```

To disable: `launchctl unload ~/Library/LaunchAgents/com.user.crossover-reset.plist`.

## Troubleshooting

See [Troubleshooting (English)](docs/TROUBLESHOOTING.en.md) / [故障排查（中文）](docs/TROUBLESHOOTING.md) for common issues. Please check it before opening an Issue.

## Repository layout

```
crossover-trial-fix/
├── .editorconfig                 # Editor and newline conventions
├── .gitattributes                # Line endings and text attributes
├── .gitignore                    # Local temporary file rules
├── .github/
│   ├── ISSUE_TEMPLATE/           # Issue form templates
│   └── PULL_REQUEST_TEMPLATE.md  # Pull request template
├── docs/
│   ├── TROUBLESHOOTING.md        # Troubleshooting (Chinese)
│   └── TROUBLESHOOTING.en.md     # Troubleshooting (English)
├── CHANGELOG.md / CHANGELOG.en.md
├── CONTRIBUTING.md               # Contributing guide and tag rules
├── LICENSE                       # MIT
├── README.md / README.en.md
├── SECURITY.md                   # Security reporting
└── crossover-trial-reset.sh      # The only executable script (path unchanged)
```

> The script stays at the repository root so existing download links and the drag-into-Terminal workflow keep working.

## Versioning and tags

Current version: `v0.2.0`. Tags follow `vMAJOR.MINOR.PATCH` (SemVer); pre-releases use `vX.Y.Z-rc.N`. See [CONTRIBUTING.md](CONTRIBUTING.md) for the full rules.

## Contributing

Issues and pull requests are welcome. Please read [CONTRIBUTING.md](CONTRIBUTING.md) first.

## License

[MIT License](LICENSE) © 2026 blackjaxx.
