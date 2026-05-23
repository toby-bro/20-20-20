#!/usr/bin/env bash
# Waybar custom module output: prints JSON with the right eye icon.
# Uses UTF-8 byte escapes for the FontAwesome glyphs so the file is safe
# to copy through tools that strip private-use codepoints:
#   U+F06E (eye)       = \xef\x81\xae  -> active
#   U+F070 (eye-slash) = \xef\x81\xb0  -> paused

FLAG_DIR="${XDG_CACHE_HOME:-$HOME/.cache}/20-20-20"
EYE_OPEN=$(printf '\xef\x81\xae')
EYE_CLOSED=$(printf '\xef\x81\xb0')

if [[ -e "$FLAG_DIR/disabled" ]]; then
    printf '{"text":"%s","tooltip":"20-20-20 paused — click to enable","class":"paused","alt":"paused"}\n' "$EYE_CLOSED"
else
    printf '{"text":"%s","tooltip":"20-20-20 active — click to pause","class":"active","alt":"active"}\n' "$EYE_OPEN"
fi
