#!/bin/bash
# Win2Mac Keyboard - Swap Cmd and Option keys
# Usage:
#   ./run.sh        Start swapping
#   ./run.sh stop   Stop swapping

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
BINARY="$SCRIPT_DIR/swap_keys"

if [ "$1" = "stop" ]; then
    pkill -f "$BINARY" 2>/dev/null && echo "已停止按键交换" || echo "没有正在运行的实例"
    exit 0
fi

if pgrep -f "$BINARY" > /dev/null 2>&1; then
    echo "按键交换已在运行中"
    exit 0
fi

if [ ! -f "$BINARY" ]; then
    echo "正在编译..."
    swiftc -O -o "$BINARY" "$SCRIPT_DIR/swap_keys.swift" -framework Cocoa
fi

"$BINARY"
