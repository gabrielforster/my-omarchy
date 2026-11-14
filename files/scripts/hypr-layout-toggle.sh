#!/usr/bin/env bash
# SUPER + L as it was before Omarchy 4.5: flip the current workspace between
# dwindle (tiling) and scrolling, nothing else.
#
# 4.5 turned the key into a three-way cycle, dwindle -> scrolling -> floating,
# where floating floats every window on the workspace, switches it to
# click-to-focus and loads titlebars. This drives Omarchy's own toggle in
# whichever direction skips floating, so saving the mode, the notification and
# the bar refresh all stay Omarchy's.
#
#   dwindle   -> next -> scrolling
#   scrolling -> back -> dwindle
#   floating  -> next -> dwindle   (a way out if one was set some other way)
set -euo pipefail

if [[ $(omarchy-hyprland-workspace-layout-current) == scrolling ]]; then
    exec omarchy-hyprland-workspace-layout-toggle back
else
    exec omarchy-hyprland-workspace-layout-toggle
fi
