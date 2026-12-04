#!/usr/bin/env bash
set -euo pipefail

# Adjust speaker or microphone volume via wpctl (WirePlumber/PipeWire),
# refresh i3status, and display a Dunst OSD progress bar.

NOTIFY_ID_SINK=9912
NOTIFY_ID_MIC=9913

refresh_bar() {
    killall -SIGUSR1 i3status >/dev/null 2>&1 || true
}

notify_sink() {
    local info pct muted
    info="$(wpctl get-volume @DEFAULT_AUDIO_SINK@)"
    pct="$(awk '{printf "%d", ($2 * 100) + 0.5}' <<< "$info")"
    if [[ "$info" == *"[MUTED]"* ]]; then
        muted=1
    else
        muted=0
    fi

    if command -v dunstify >/dev/null 2>&1; then
        if (( muted )); then
            dunstify -r "$NOTIFY_ID_SINK" -u low -t 1500 \
                -h "int:value:0" \
                "Volume" "Muted (${pct}%)" >/dev/null 2>&1 || true
        else
            dunstify -r "$NOTIFY_ID_SINK" -u low -t 1500 \
                -h "int:value:$pct" \
                "Volume" "${pct}%" >/dev/null 2>&1 || true
        fi
    fi
}

notify_mic() {
    local info pct
    info="$(wpctl get-volume @DEFAULT_AUDIO_SOURCE@)"
    pct="$(awk '{printf "%d", ($2 * 100) + 0.5}' <<< "$info")"

    if command -v dunstify >/dev/null 2>&1; then
        if [[ "$info" == *"[MUTED]"* ]]; then
            dunstify -r "$NOTIFY_ID_MIC" -u low -t 1500 \
                -h "int:value:0" \
                "Microphone" "Muted" >/dev/null 2>&1 || true
        else
            dunstify -r "$NOTIFY_ID_MIC" -u low -t 1500 \
                -h "int:value:$pct" \
                "Microphone" "Active (${pct}%)" >/dev/null 2>&1 || true
        fi
    fi
}

case "${1:-}" in
    up)
        wpctl set-volume -l 1.0 @DEFAULT_AUDIO_SINK@ 5%+
        refresh_bar
        notify_sink
        ;;
    down)
        wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-
        refresh_bar
        notify_sink
        ;;
    mute)
        wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle
        refresh_bar
        notify_sink
        ;;
    mic-mute)
        wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle
        refresh_bar
        notify_mic
        ;;
    *)
        echo "Usage: $0 {up|down|mute|mic-mute}" >&2
        exit 2
        ;;
esac
