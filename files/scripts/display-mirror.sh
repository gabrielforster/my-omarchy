#!/usr/bin/env bash
# Mirror the laptop display onto the first connected external monitor.
# Thin wrapper over Omarchy's own toggle, so the state survives a Hyprland
# reload and `omarchy-hyprland-monitor-internal-mirror recover` drops it when
# the external is unplugged. SUPER+CTRL+ALT+Delete toggles the same thing.
set -euo pipefail
exec omarchy-hyprland-monitor-internal-mirror on
