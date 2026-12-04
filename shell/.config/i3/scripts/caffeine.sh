#!/usr/bin/env bash
set -euo pipefail

# Toggle or manage Caffeine Mode for X11 + i3:
# - ON:  disables X11 screensaver & DPMS, blocks idle-sleep, and keeps systemd idle inhibitor active.
#        (Does NOT block handle-lid-switch so closing the laptop lid still suspends safely.)
# - OFF: restores screensaver & DPMS timeouts and removes idle inhibitor.

LOCK_TIMEOUT_SEC="${LOCK_TIMEOUT_SEC:-300}"   # 5 min -> xss-lock triggers lock.sh
DPMS_TIMEOUT_SEC="${DPMS_TIMEOUT_SEC:-360}"   # 6 min -> turn off display

RUNTIME_DIR="${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"
FLAG_FILE="$RUNTIME_DIR/caffeine.active"
PID_FILE="$RUNTIME_DIR/caffeine-inhibit.pid"
BAR_FILE="$RUNTIME_DIR/caffeine.status"
NOTIFY_ID=9910

notify() {
    local summary="$1"
    local body="$2"
    local urgency="${3:-low}"
    if command -v dunstify >/dev/null 2>&1; then
        dunstify -r "$NOTIFY_ID" -u "$urgency" -t 2500 "$summary" "$body" >/dev/null 2>&1 || true
    elif command -v notify-send >/dev/null 2>&1; then
        notify-send -u "$urgency" -t 2500 "$summary" "$body" >/dev/null 2>&1 || true
    fi
}

refresh_bar() {
    killall -SIGUSR1 i3status >/dev/null 2>&1 || true
}

apply_normal_xset() {
    if command -v xset >/dev/null 2>&1; then
        xset s "$LOCK_TIMEOUT_SEC" "$LOCK_TIMEOUT_SEC"
        xset +dpms
        xset dpms "$DPMS_TIMEOUT_SEC" "$DPMS_TIMEOUT_SEC" "$DPMS_TIMEOUT_SEC"
    fi
}

stop_inhibitor() {
    if [[ -f "$PID_FILE" ]]; then
        local pid
        pid="$(cat "$PID_FILE" 2>/dev/null || true)"
        if [[ -n "$pid" ]] && kill -0 "$pid" 2>/dev/null; then
            kill "$pid" 2>/dev/null || true
        fi
        rm -f "$PID_FILE"
    fi
}

enable_caffeine() {
    touch "$FLAG_FILE"
    printf '󰅶 Caffeine' > "$BAR_FILE"

    if command -v xset >/dev/null 2>&1; then
        xset s off -dpms
    else
        notify "Caffeine Mode" "Warning: xorg-xset (xset) is not installed; DPMS not updated." "normal"
    fi

    stop_inhibitor
    if command -v systemd-inhibit >/dev/null 2>&1; then
        systemd-inhibit --what=idle --who="Caffeine" --why="User enabled caffeine mode" \
            sleep infinity >/dev/null 2>&1 &
        echo "$!" > "$PID_FILE"
    fi

    refresh_bar
    notify "Caffeine Mode: ON" "Auto-lock, screen off, and auto-sleep are paused."
}

disable_caffeine() {
    local silent="${1:-0}"
    rm -f "$FLAG_FILE"
    : > "$BAR_FILE"

    stop_inhibitor
    apply_normal_xset
    refresh_bar

    if [[ "$silent" != "1" ]]; then
        notify "Caffeine Mode: OFF" "Idle lock (${LOCK_TIMEOUT_SEC}s) and DPMS (${DPMS_TIMEOUT_SEC}s) restored."
    fi
}

case "${1:-toggle}" in
    on|enable)
        enable_caffeine
        ;;
    off|disable)
        disable_caffeine 0
        ;;
    init)
        disable_caffeine 1
        ;;
    toggle)
        if [[ -f "$FLAG_FILE" ]]; then
            disable_caffeine 0
        else
            enable_caffeine
        fi
        ;;
    status)
        if [[ -f "$FLAG_FILE" ]]; then
            echo "ON"
        else
            echo "OFF"
        fi
        ;;
    *)
        echo "Usage: $0 {toggle|on|off|init|status}" >&2
        exit 2
        ;;
esac
