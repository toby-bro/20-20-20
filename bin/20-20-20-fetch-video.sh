#!/usr/bin/env bash
# Download the 20-20-20 break video once into the cache. No-op if already present.
set -euo pipefail

CACHE_DIR="${XDG_CACHE_HOME:-$HOME/.cache}/20-20-20"
VIDEO="$CACHE_DIR/eye.mp4"
URL="https://www.youtube.com/watch?v=yQTa9UlZNUk"

mkdir -p "$CACHE_DIR"

if [[ -s "$VIDEO" ]]; then
    exit 0
fi

# Pick a small-ish mp4: 360p or best available <=480p, single file (no merge needed).
yt-dlp \
    --no-playlist \
    --quiet --no-warnings \
    -f 'best[ext=mp4][height<=480]/best[height<=480]/best' \
    -o "$VIDEO" \
    "$URL"

echo "Downloaded $VIDEO"
