#!/usr/bin/env bash

set -e  # 遇到错误即退出，方便排查

echo "=== CrossOver Trial Reset Script ==="
echo "Started at: $(date)"
echo

# 定位 CrossOver 可执行文件
CO_PWD=~/Applications/CrossOver.app/Contents/MacOS
[ -d "${CO_PWD}" ] || CO_PWD=/Applications/CrossOver.app/Contents/MacOS
if [ ! -d "${CO_PWD}" ]; then
    echo "[ERROR] Could not locate CrossOver binary. Exiting."
    exit 1
fi
echo "[INFO] CrossOver path: ${CO_PWD}"

# 杀掉所有 CrossOver 进程
echo "[INFO] Killing running CrossOver processes..."
pkill -9 CrossOver 2>/dev/null || echo "[INFO] No running CrossOver processes found."

sleep 2

# 设置新的 RFC3339 UTC 时间（往前拨 3 小时）
DATETIME=$(date -u -v -3H '+%Y-%m-%dT%TZ')
PLIST=~/Library/Preferences/com.codeweavers.CrossOver.plist

if [ -f "${PLIST}" ]; then
    echo "[INFO] Updating trial start date in preferences..."
    plutil -replace FirstRunDate -date "${DATETIME}" "${PLIST}" 2>/dev/null || \
        echo "[WARNING] Failed to update FirstRunDate (plist may be locked)."
    plutil -replace SULastCheckTime -date "${DATETIME}" "${PLIST}" 2>/dev/null || \
        echo "[WARNING] Failed to update SULastCheckTime."
else
    echo "[WARNING] CrossOver plist not found. Skipping plist update."
fi

# 清理各 Bottle 中的 system.reg 条目
BOTTLE_DIR="$HOME/Library/Application Support/CrossOver/Bottles"
echo "[INFO] Cleaning system.reg entries from bottles..."
for file in "${BOTTLE_DIR}"/*/system.reg; do
    [ -f "${file}" ] || continue
    # 删除匹配的行及其后 6 行（共 7 行）
    sed -i '' -e "/^\[Software\\\\CodeWeavers\\\\CrossOver\\\\cxoffice\]/,+6d" "${file}" && \
        echo "  → Cleaned ${file}"
done

# 删除 .update-timestamp 文件
echo "[INFO] Removing .update-timestamp files..."
for update_file in "${BOTTLE_DIR}"/*/.update-timestamp; do
    if [ -f "${update_file}" ]; then
        rm -f "${update_file}" && echo "  → Deleted ${update_file}"
    fi
done

# 发送 macOS 通知
/usr/bin/osascript -e "display notification \"Trial date reset to ${DATETIME}\" with title \"CrossOver Trial Reset\"" 2>/dev/null || true
/usr/bin/osascript -e "display notification \"Bottle timestamps removed\" with title \"CrossOver Trial Reset\"" 2>/dev/null || true

# 启动 CrossOver（用 open 命令更稳妥）
echo "[INFO] Launching CrossOver..."
open -a "${CO_PWD%/Contents/MacOS}/CrossOver.app"  # 取上一级目录

echo
echo "=== Done ==="
