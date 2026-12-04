#!/usr/bin/env bash
set -euo pipefail

# Adjust screen or keyboard backlight brightness via brightnessctl
# and display a Dunst OSD progress bar.

NOTIFY_ID=9911

notify_bar() {
    local title="$1"
    local pct="$2"
    if command -v dunstify >/dev/null 2>&1; then
        dunstify -r "$NOTIFY_ID" -u low -t 1500 \
            -h "int:value:$pct" \
            "$title" "${pct}%" >/dev/null 2>&1 || true
    fi
}

case "${1:-}" in
    up)
        brightnessctl -q -c backlight set 5%+
        pct="$(brightnessctl -m -c backlight | cut -d, -f4 | tr -d '%')"
        notify_bar "Brightness" "$pct"
        ;;
    down)
        max_val="$(brightnessctl -c backlight max)"
        min_val=$(( max_val / 100 ))
        (( min_val < 1 )) && min_val=1
        brightnessctl -q -c backlight --min-value="$min_val" set 5%-
        pct="$(brightnessctl -m -c backlight | cut -d, -f4 | tr -d '%')"
        notify_bar "Brightness" "$pct"
        ;;
    kbd-up)
        brightnessctl -q -d '*::kbd_backlight' set 1+ 2>/dev/null || exit 0
        pct="$(brightnessctl -m -d '*::kbd_backlight' | cut -d, -f4 | tr -d '%')"
        notify_bar "Keyboard Backlight" "$pct"
        ;;
    kbd-down)
        brightnessctl -q -d '*::kbd_backlight' set 1- 2>/dev/null || exit 0
        pct="$(brightnessctl -m -d '*::kbd_backlight' | cut -d, -f4 | tr -d '%')"
        notify_bar "Keyboard Backlight" "$pct"
        ;;
    *)
        echo "Usage: $0 {up|down|kbd-up|kbd-down}" >&2
        exit 2
        ;;
esac
