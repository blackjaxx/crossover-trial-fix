#!/usr/bin/env bash

set -e  # 遇到错误即退出，方便排查

echo "=== CrossOver Trial Reset Script ==="
echo "Started at: $(date)"
echo

# 定位 CrossOver.app（同时支持 ~/Applications 和 /Applications，以及 sandboxed 容器）
CO_APP=""
for candidate in \
    "$HOME/Applications/CrossOver.app" \
    "/Applications/CrossOver.app"; do
    if [ -d "$candidate" ]; then
        CO_APP="$candidate"
        break
    fi
done

if [ -z "$CO_APP" ]; then
    echo "[ERROR] Could not locate CrossOver.app. Exiting." >&2
    exit 1
fi
CO_PWD="$CO_APP/Contents/MacOS"
echo "[INFO] CrossOver path: $CO_APP"

# 优雅退出 CrossOver（用 AppleScript 比 pkill 更彻底，sandboxed 子进程会被一起收掉）
echo "[INFO] Quitting CrossOver gracefully..."
if pgrep -x CrossOver >/dev/null 2>&1; then
    osascript -e 'tell application id "com.codeweavers.CrossOver" to quit' 2>/dev/null \
        || killall CrossOver 2>/dev/null \
        || pkill -9 -f "CrossOver.app" 2>/dev/null \
        || true
    # 等进程真正退出，最多 10 秒
    for _ in $(seq 1 20); do
        pgrep -x CrossOver >/dev/null 2>&1 || break
        sleep 0.5
    done
    if pgrep -x CrossOver >/dev/null 2>&1; then
        echo "[WARNING] CrossOver still running after 10s; continuing anyway."
    else
        echo "[INFO] CrossOver exited."
    fi
else
    echo "[INFO] No running CrossOver processes found."
fi

# 设置新的 RFC3339 UTC 时间（往前拨 3 小时）
DATETIME=$(date -u -v -3H '+%Y-%m-%dT%TZ')

# 探测 plist 真实路径：sandboxed app 存于 Containers，非 sandboxed 存于 Preferences
PLIST=""
for candidate in \
    "$HOME/Library/Containers/com.codeweavers.CrossOver/Data/Library/Preferences/com.codeweavers.CrossOver.plist" \
    "$HOME/Library/Preferences/com.codeweavers.CrossOver.plist"; do
    if [ -f "$candidate" ]; then
        PLIST="$candidate"
        break
    fi
done

if [ -n "$PLIST" ]; then
    echo "[INFO] Updating trial start date in: $PLIST"
    if ! plutil -replace FirstRunDate   -date "$DATETIME" "$PLIST" 2>/dev/null; then
        echo "[ERROR] Failed to update FirstRunDate in $PLIST" >&2
        exit 1
    fi
    if ! plutil -replace SULastCheckTime -date "$DATETIME" "$PLIST" 2>/dev/null; then
        echo "[ERROR] Failed to update SULastCheckTime in $PLIST" >&2
        exit 1
    fi
else
    echo "[WARNING] CrossOver plist not found in either sandboxed or non-sandboxed location. Skipping plist update."
fi

# 清理各 Bottle 中的 system.reg 条目
BOTTLE_DIR="$HOME/Library/Application Support/CrossOver/Bottles"
echo "[INFO] Cleaning system.reg entries from bottles..."
shopt -s nullglob  # 避免 glob 不匹配时字面输出
for file in "$BOTTLE_DIR"/*/system.reg; do
    # 删除匹配的行及其后 6 行（共 7 行）
    if sed -i '' -e "/^\\[Software\\\\CodeWeavers\\\\CrossOver\\\\cxoffice\\]/,+6d" "$file"; then
        echo "  → Cleaned $file"
    else
        echo "[WARNING] Failed to clean $file" >&2
    fi
done

# 删除 .update-timestamp 文件
echo "[INFO] Removing .update-timestamp files..."
for update_file in "$BOTTLE_DIR"/*/.update-timestamp; do
    if [ -f "$update_file" ]; then
        rm -f "$update_file" && echo "  → Deleted $update_file"
    fi
done
shopt -u nullglob

# 发送 macOS 通知
/usr/bin/osascript -e "display notification \"Trial date reset to ${DATETIME}\" with title \"CrossOver Trial Reset\"" 2>/dev/null || true
/usr/bin/osascript -e "display notification \"Bottle timestamps removed\" with title \"CrossOver Trial Reset\"" 2>/dev/null || true

# 启动 CrossOver（直接传 .app 路径，不要再拼 /Contents/MacOS）
echo "[INFO] Launching CrossOver..."
if ! open -a "$CO_APP"; then
    echo "[ERROR] Failed to launch CrossOver at $CO_APP" >&2
    exit 1
fi

echo
echo "=== Done ==="
