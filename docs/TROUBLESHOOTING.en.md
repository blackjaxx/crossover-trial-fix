# Troubleshooting

简体中文 · [English](TROUBLESHOOTING.en.md)

This page covers common errors and how to resolve them. All commands are run in macOS Terminal.

## `[ERROR] Could not locate CrossOver.app`

The script only probes `~/Applications/CrossOver.app` and `/Applications/CrossOver.app`.

- Make sure CrossOver is installed in one of those locations; if it is elsewhere, move it to `/Applications/`.
- Confirm with:

```bash
ls -ld /Applications/CrossOver.app "$HOME/Applications/CrossOver.app"
```

## `[WARNING] CrossOver plist not found in either sandboxed or non-sandboxed location...`

Neither candidate path exists, so the script skips the plist update.

- Launch CrossOver normally once so it creates the plist, then run the script again.
- Check the actual files:

```bash
ls -l "$HOME/Library/Containers/com.codeweavers.CrossOver/Data/Library/Preferences/com.codeweavers.CrossOver.plist"
ls -l "$HOME/Library/Preferences/com.codeweavers.CrossOver.plist"
```

- On CrossOver 26+ you should see the sandboxed container path; if only the older non-sandboxed path exists, the script writes there instead.

## `[ERROR] Failed to update FirstRunDate` / `SULastCheckTime`

When `plutil` fails, the script exits with code 1 so a silent no-op cannot look like success.

- Make sure CrossOver is completely quit.
- Check the plist format: `plutil -lint <plist path>`.
- Check permissions: your user must be able to write to the file.
- macOS privacy settings may block Terminal from accessing `~/Library/Containers/`. Enable **Full Disk Access** for your terminal app under **System Settings → Privacy & Security → Full Disk Access**, then rerun the script.

## `[WARNING] CrossOver still running after 10s; continuing anyway.`

The script tried an AppleScript quit and waited up to 10 seconds, but some processes are still alive.

- Search for CrossOver in Activity Monitor and quit remaining processes manually.
- Alternatively run `killall CrossOver` and rerun the script.
- The warning does not abort the script, but a clean quit is recommended so registry and timestamp cleanup takes effect.

## `[ERROR] Failed to launch CrossOver at ...`

- Confirm the `.app` path exists and opens normally: double-click the app or run `open -a /Applications/CrossOver.app`.
- Make sure the script was not given a path with `/Contents/MacOS` appended; current versions pass the detected `.app` path directly.
- If you run the script from Downloads, check whether macOS quarantine blocks it: `xattr -d com.apple.quarantine <script path>` (only when you trust the source).

## Trial days did not reset

- Open **CrossOver → About CrossOver** to check the displayed days; some versions refresh only after restarting the app.
- Review the log for the plist path and the results of `system.reg` / `.update-timestamp` cleanup.
- Compare your CrossOver version with the [tested environment](../README.md#tested-environment); different versions may change storage locations.
- If the issue persists, open an Issue using the checklist below.

## crontab or LaunchAgent did not run

- The script must use an absolute path and be executable (`chmod +x`).
- When using `$HOME/crossover-trial-reset.sh` in crontab, confirm `HOME` is what you expect; otherwise write the full path.
- Do not leave the `REPLACE_WITH_YOUR_USERNAME` placeholder in the LaunchAgent `ProgramArguments`.
- Check the load state: `launchctl list | grep com.user.crossover-reset`.
- cron and launchd can also be subject to Full Disk Access restrictions; grant access to the relevant process as described above.

## Before opening an Issue

- Your macOS version, CrossOver version, and script version tag (for example `v0.2.0`).
- The full terminal output, with usernames and absolute paths redacted.
- Reproduction steps and the expected result.

The template collects this information for you: [Bug report](https://github.com/blackjaxx/crossover-trial-fix/issues/new?template=bug_report.yml).
