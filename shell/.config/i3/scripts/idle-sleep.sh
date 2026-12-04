#!/usr/bin/env bash
set -euo pipefail

# Idle auto-sleep daemon for X11 + i3.
# Suspends the system when X11 user idle time (via xprintidle) exceeds threshold,
# unless Caffeine Mode is active or audio is currently playing.
# xss-lock (--transfer-sleep-lock) handles locking right before suspend.

SLEEP_BAT_SEC="${SLEEP_BAT_SEC:-900}"     # 15 min on battery
SLEEP_AC_SEC="${SLEEP_AC_SEC:-1800}"      # 30 min on AC (set 0 to disable)
CHECK_INTERVAL_SEC="${CHECK_INTERVAL_SEC:-20}"
SKIP_SLEEP_ON_AUDIO="${SKIP_SLEEP_ON_AUDIO:-1}"

RUNTIME_DIR="${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"
CAFFEINE_FLAG="$RUNTIME_DIR/caffeine.active"
LOCK_FILE="$RUNTIME_DIR/idle-sleep.lock"

# Ensure only one instance runs per user session
exec 9>"$LOCK_FILE"
flock -n 9 || exit 0

if ! command -v xprintidle >/dev/null 2>&1; then
    exit 0
fi

is_on_ac() {
    local ps type online
    for ps in /sys/class/power_supply/*; do
        [[ -d "$ps" ]] || continue
        type="$(cat "$ps/type" 2>/dev/null || true)"
        if [[ "$type" == "Mains" || "$type" == "USB" ]]; then
            online="$(cat "$ps/online" 2>/dev/null || echo 0)"
            if [[ "$online" == "1" ]]; then
                return 0
            fi
        fi
    done
    return 1
}

is_audio_playing() {
    [[ "$SKIP_SLEEP_ON_AUDIO" == "1" ]] || return 1
    command -v pactl >/dev/null 2>&1 || return 1
    pactl list sink-inputs 2>/dev/null | grep -q "Corked: no"
}

last_resume_ts="$(date +%s)"

while sleep "$CHECK_INTERVAL_SEC"; do
    # Skip while Caffeine Mode is enabled
    if [[ -f "$CAFFEINE_FLAG" ]]; then
        continue
    fi

    # Determine timeout based on AC vs Battery
    if is_on_ac; then
        threshold_sec="$SLEEP_AC_SEC"
    else
        threshold_sec="$SLEEP_BAT_SEC"
    fi

    # 0 disables auto-sleep for that power source
    if (( threshold_sec <= 0 )); then
        continue
    fi

    # Prevent immediate re-suspend right after waking up
    now_ts="$(date +%s)"
    if (( now_ts - last_resume_ts < threshold_sec )); then
        continue
    fi

    idle_ms="$(xprintidle 2>/dev/null || echo 0)"
    threshold_ms=$(( threshold_sec * 1000 ))

    if (( idle_ms >= threshold_ms )); then
        if is_audio_playing; then
            continue
        fi

        systemctl suspend || true
        last_resume_ts="$(date +%s)"
        # Re-apply X11 DPMS/screensaver timeouts after resume if not in caffeine mode
        if [[ ! -f "$CAFFEINE_FLAG" ]] && [[ -x "$HOME/.config/i3/scripts/caffeine.sh" ]]; then
            "$HOME/.config/i3/scripts/caffeine.sh" init || true
        fi
    fi
done
