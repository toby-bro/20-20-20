#!/usr/bin/env bash
# Plays the cached break video in ASCII via tplay for 20 seconds.
# tplay's own controls apply: 'q' quits early.
set -euo pipefail

export PATH="$HOME/.cargo/bin:$PATH"
VIDEO="${XDG_CACHE_HOME:-$HOME/.cache}/20-20-20/eye.mp4"

# Custom density ramp: lightest -> darkest.
CHARMAP=' .:-=+*#%@'

exec timeout --foreground 20s tplay -x -l -c "$CHARMAP" "$VIDEO"
