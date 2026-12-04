#!/usr/bin/env bash
set -euo pipefail

# Capture full screen, focused window, or interactive region via flameshot.
# Usage: screenshot.sh <full|window|region> [clipboard|save]
target="${1:-region}"
dest="${2:-clipboard}"
save_dir="$HOME/Pictures/Screenshoots"

if [[ "$dest" == "save" ]]; then
    mkdir -p "$save_dir"
    dest_args=(-p "$save_dir")
else
    dest_args=(-c)
fi

case "$target" in
    full)
        exec flameshot full "${dest_args[@]}"
        ;;
    region)
        exec flameshot gui "${dest_args[@]}"
        ;;
    window)
        region="$(python3 - <<'PY'
import json, subprocess

tree = json.loads(subprocess.check_output(["i3-msg", "-t", "get_tree"]))

def find_focused(node):
    if node.get("focused"):
        return node
    for child in node.get("nodes", []) + node.get("floating_nodes", []):
        res = find_focused(child)
        if res is not None:
            return res
    return None

node = find_focused(tree)
if node and node.get("window") is not None:
    r = node["rect"]
    if r["width"] > 0 and r["height"] > 0:
        print(f"{r['width']}x{r['height']}+{r['x']}+{r['y']}")
PY
)"
        if [[ -n "$region" ]]; then
            exec flameshot gui --region "$region" -s "${dest_args[@]}"
        else
            exec flameshot full "${dest_args[@]}"
        fi
        ;;
    *)
        echo "Usage: $0 <full|window|region> [clipboard|save]" >&2
        exit 2
        ;;
esac
