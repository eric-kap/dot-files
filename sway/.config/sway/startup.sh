#!/usr/bin/env bash

# Externals pinned by serial — DP port numbering doesn't match physical order
out_by_serial() { swaymsg -t get_outputs | jq -r --arg s "$1" 'first(.[] | select(.serial == $s) | .name)'; }
CENTER=$(swaymsg -t get_outputs | jq -r 'first(.[] | select(.name | startswith("eDP")) | .name)')
VAN_LEFT=$(out_by_serial GT8XFD4)
VAN_RIGHT=$(out_by_serial HT8XFD4)

if [[ -n $VAN_LEFT && -n $VAN_RIGHT ]]; then
    # Vancouver: 2560x1440 externals up-left/up-right, laptop corners touching theirs
    LEFT=$VAN_LEFT RIGHT=$VAN_RIGHT
    swaymsg "output $LEFT resolution 2560x1440 scale 1 position 0 0"
    swaymsg "output $CENTER resolution 3840x2400 scale 2 position 2560 1440"
    swaymsg "output $RIGHT resolution 2560x1440 scale 1 position 4480 0"
else
    # London: 4K externals 2560x1440 logical side by side; laptop centered below
    LEFT=$(out_by_serial 2TWJ934)
    RIGHT=$(out_by_serial 3L58LJ4)
    swaymsg "output $LEFT resolution 3840x2160 scale 1.5 position 0 0"
    swaymsg "output $RIGHT resolution 3840x2160 scale 1.5 position 2560 0"
    swaymsg "output $CENTER resolution 3840x2400 scale 2 position 1600 1440"
fi
swaymsg "workspace 1 output $LEFT"
swaymsg "workspace 2 output $CENTER"
swaymsg "workspace 3 output $RIGHT"

# Export Wayland env to systemd so xdg-desktop-portal-wlr can connect.
systemctl --user import-environment WAYLAND_DISPLAY XDG_CURRENT_DESKTOP SWAYSOCK
dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP SWAYSOCK
# Pre-start portal in background so it's ready before waybar needs it.
systemctl --user start xdg-desktop-portal &

swaymsg 'workspace 1; layout splitv'

launch() { pgrep -f "$1" > /dev/null || "$@" & }

launch nm-applet --indicator
launch blueman-applet
launch wezterm
launch firefox
