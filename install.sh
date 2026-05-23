#!/usr/bin/env bash
# Install 20-20-20 by symlinking everything from this repo into the user's
# config. Edits to repo files take effect immediately without re-running.
# Idempotent: re-running just refreshes the symlinks.
set -euo pipefail

REPO_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

BIN_DIR="$HOME/.local/bin"
SYSTEMD_DIR="$HOME/.config/systemd/user"
SWAY_DIR="$HOME/.config/sway/config.d"
WAYBAR_DIR="$HOME/.config/waybar"
CACHE_DIR="${XDG_CACHE_HOME:-$HOME/.cache}/20-20-20"

mkdir -p "$BIN_DIR" "$SYSTEMD_DIR" "$SWAY_DIR" "$WAYBAR_DIR/scripts" "$CACHE_DIR"

# Make sure the source scripts are executable in the repo (symlinks inherit).
chmod +x "$REPO_DIR/bin/"*.sh "$REPO_DIR/waybar/"*.sh

# link <src> <dest>: replaces any existing file/symlink with a symlink to src.
link() {
    local src="$1" dst="$2"
    ln -sfn "$src" "$dst"
    printf '  %s -> %s\n' "$dst" "$src"
}

echo "==> Symlinking scripts into $BIN_DIR"
link "$REPO_DIR/bin/20-20-20-popup.sh"       "$BIN_DIR/20-20-20-popup.sh"
link "$REPO_DIR/bin/20-20-20-tick.sh"        "$BIN_DIR/20-20-20-tick.sh"
link "$REPO_DIR/bin/20-20-20-toggle.sh"      "$BIN_DIR/20-20-20-toggle.sh"
link "$REPO_DIR/bin/20-20-20-fetch-video.sh" "$BIN_DIR/20-20-20-fetch-video.sh"
link "$REPO_DIR/waybar/20-20-20-status.sh"   "$BIN_DIR/waybar-20-20-20-status.sh"

echo "==> Symlinking systemd user units into $SYSTEMD_DIR"
link "$REPO_DIR/systemd/20-20-20.service" "$SYSTEMD_DIR/20-20-20.service"
link "$REPO_DIR/systemd/20-20-20.timer"   "$SYSTEMD_DIR/20-20-20.timer"

echo "==> Symlinking sway snippet into $SWAY_DIR"
link "$REPO_DIR/sway/20-20-20" "$SWAY_DIR/20-20-20"

echo "==> Checking dependencies"
for cmd in kitty jq swaymsg yt-dlp; do
    command -v "$cmd" >/dev/null || echo "  MISSING: $cmd" >&2
done
if ! command -v tplay >/dev/null && [[ ! -x "$HOME/.cargo/bin/tplay" ]]; then
    echo "  MISSING: tplay (install with: cargo install tplay)" >&2
fi

echo "==> Fetching break video (once, if missing)"
"$BIN_DIR/20-20-20-fetch-video.sh" || echo "  (video fetch failed — will retry on first tick)"

echo "==> Enabling systemd timer"
systemctl --user daemon-reload
systemctl --user enable --now 20-20-20.timer

echo "==> Reloading sway"
swaymsg reload >/dev/null 2>&1 || true

cat <<EOF

== Manual steps remaining ==

1. Edit ~/.config/waybar/config.jsonc:
   - ADD the "custom/eyebreak" module (see waybar/config.snippet.jsonc)
   - REPLACE the existing "idle_inhibitor" block with the Zzz-icon version
   - ADD "custom/eyebreak" to the "group/utility" modules array
2. (Optional) Append waybar/style.snippet.css to ~/.config/waybar/style.css.
3. Reload waybar:  pkill waybar && setsid -f waybar </dev/null >/dev/null 2>&1

== Status ==
   Next fire:   systemctl --user list-timers 20-20-20.timer
   Toggle:      ~/.local/bin/20-20-20-toggle.sh           # pause/resume
   Test now:    ~/.local/bin/20-20-20-tick.sh -v          # verbose dry-fire
   Logs:        journalctl --user -u 20-20-20.service -n 50

EOF
