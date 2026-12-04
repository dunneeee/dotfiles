#!/usr/bin/env bash
set -euo pipefail

# Lock screen with i3lock-color using Catppuccin Mocha palette.
# Always runs in foreground (--nofork) so xss-lock --transfer-sleep-lock works reliably.
exec i3lock \
    --nofork \
    --blur=6 \
    --clock \
    --indicator \
    --radius=110 \
    --ring-width=8 \
    --inside-color=1e1e2ecc \
    --ring-color=45475aff \
    --line-uses-inside \
    --keyhl-color=89b4faff \
    --bshl-color=f38ba8ff \
    --separator-color=1e1e2eff \
    --insidever-color=1e1e2ecc \
    --ringver-color=cba6f7ff \
    --insidewrong-color=2b161bcc \
    --ringwrong-color=f38ba8ff \
    --verif-color=cdd6f4ff \
    --wrong-color=f38ba8ff \
    --modif-color=f9e2afff \
    --time-color=cdd6f4ff \
    --date-color=a6adc8ff \
    --time-str="%H:%M" \
    --date-str="%a, %d %b %Y" \
    --time-font="JetBrainsMono Nerd Font" \
    --date-font="JetBrainsMono Nerd Font" \
    --verif-font="JetBrainsMono Nerd Font" \
    --wrong-font="JetBrainsMono Nerd Font" \
    --verif-text="Verifying..." \
    --wrong-text="Wrong!" \
    --noinput-text="" \
    "$@"
