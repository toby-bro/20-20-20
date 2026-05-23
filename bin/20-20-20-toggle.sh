#!/usr/bin/env bash
# Toggle 20-20-20 enable/disable. Used by the waybar module on-click.
set -euo pipefail

FLAG_DIR="${XDG_CACHE_HOME:-$HOME/.cache}/20-20-20"
DISABLED="$FLAG_DIR/disabled"
mkdir -p "$FLAG_DIR"

case "${1:-toggle}" in
    on)      rm -f "$DISABLED" ;;
    off)     : > "$DISABLED" ;;
    status)  [[ -e "$DISABLED" ]] && echo off || echo on ;;
    toggle)
        if [[ -e "$DISABLED" ]]; then
            rm -f "$DISABLED"
        else
            : > "$DISABLED"
        fi
        ;;
esac

# Refresh waybar custom module (signal 8 -> SIGRTMIN+8).
pkill -RTMIN+8 waybar 2>/dev/null || true
