#!/usr/bin/env bash
# Fired by systemd timer. Shows the popup if 20-20-20 is enabled and the
# laptop display is currently active.
#
# Set VERBOSE=1 (or pass -v) to log decisions to stderr.
# Logs are visible via:  journalctl --user -u 20-20-20.service -n 50
set -euo pipefail

# tplay lives in ~/.cargo/bin, which systemd user units don't have on PATH by default.
export PATH="$HOME/.cargo/bin:$HOME/.local/bin:$PATH"

FLAG_DIR="${XDG_CACHE_HOME:-$HOME/.cache}/20-20-20"
VIDEO="$FLAG_DIR/eye.mp4"

# Set OVERRIDE_BACKGROUND=true to paint the kitty popup warm orangy-yellow.
# Default (false) keeps kitty's own theme.
OVERRIDE_BACKGROUND=false

: "${VERBOSE:=0}"
if [[ "${1:-}" == "-v" || "${1:-}" == "--verbose" ]]; then
    VERBOSE=1
fi

log() {
    if [[ "$VERBOSE" == "1" ]]; then
        printf '[20-20-20 %s] %s\n' "$(date +%H:%M:%S)" "$*" >&2
    fi
}
skip() { log "SKIP: $*"; exit 0; }

log "tick started"

if [[ -e "$FLAG_DIR/disabled" ]]; then
    skip "paused (flag $FLAG_DIR/disabled exists)"
fi

export SWAYSOCK="${SWAYSOCK:-$(ls /run/user/$(id -u)/sway-ipc.$(id -u).*.sock 2>/dev/null | head -1)}"
if [[ -z "${SWAYSOCK:-}" || ! -S "$SWAYSOCK" ]]; then
    skip "no sway IPC socket (sway not running?)"
fi

active=$(swaymsg -t get_outputs | jq -r '.[] | select(.name=="eDP-1") | .active')
if [[ "$active" != "true" ]]; then
    skip "eDP-1 not active (active=$active)"
fi

# Skip if the session is locked (swaylock etc.) — popup would render invisibly
# under the lock screen.
locked=$(loginctl show-session "${XDG_SESSION_ID:-}" -p LockedHint --value 2>/dev/null || true)
if [[ "$locked" == "yes" ]] || pgrep -x swaylock >/dev/null; then
    skip "session locked (LockedHint=$locked)"
fi

# Only count actual app containers (con/floating_con) — sway sets fullscreen_mode=1
# on every workspace by default, so we must exclude type=="workspace" etc.
fs_count=$(swaymsg -t get_tree \
    | jq '[.nodes[] | select(.name=="eDP-1") | .. | objects
           | select(.type? == "con" or .type? == "floating_con")
           | select((.fullscreen_mode // 0) > 0)] | length')
if [[ "${fs_count:-0}" -gt 0 ]]; then
    skip "fullscreen window on eDP-1 (count=$fs_count)"
fi

if [[ ! -s "$VIDEO" ]]; then
    log "video missing at $VIDEO — fetching"
    if ! "$HOME/.local/bin/20-20-20-fetch-video.sh"; then
        skip "video fetch failed"
    fi
fi

log "launching popup (OVERRIDE_BACKGROUND=$OVERRIDE_BACKGROUND)"

kitty_args=(
    --class 20-20-20-popup
    --title 20-20-20-popup
    --override font_size=14
    --override window_padding_width=0
    --override cursor_shape=beam
    --override enable_audio_bell=no
    --override confirm_os_window_close=0
)
if [[ "$OVERRIDE_BACKGROUND" == "true" ]]; then
    kitty_args+=(
        --override background=#f5c971
        --override foreground=#3a2810
    )
fi

exec kitty "${kitty_args[@]}" "$HOME/.local/bin/20-20-20-popup.sh"
