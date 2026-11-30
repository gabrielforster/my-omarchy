#!/usr/bin/env bash
# Undo display-mirror.sh: each monitor gets its own workspace area again
# (positions come from ~/.config/hypr/monitors.lua, `position = "auto"` by default).
set -euo pipefail
exec omarchy-hyprland-monitor-internal-mirror off
