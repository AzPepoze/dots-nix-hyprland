#!/usr/bin/env bash

# Robust UI Reload Script
echo "Reloading UI..."

# 1. Kill everything thoroughly
pkill -9 -f ".qs-wrapped" || true
pkill -9 -f "quickshell" || true
pkill -9 -f "qs -c" || true
pkill -9 -f "ydotool" || true

# 2. Ensure dependencies are running
if ! pgrep -x kded6 >/dev/null; then
    kded6 &
fi

# 3. Reload Hyprland config
hyprctl reload || true

# 4. Wait a moment for things to settle
sleep 0.5

# 5. Set environment and start Quickshell
export qsConfig=ii
export XDG_DATA_DIRS="$HOME/.local/share:$HOME/.nix-profile/share:/etc/profiles/per-user/$USER/share:/run/current-system/sw/share:$HOME/.local/share/flatpak/exports/share:/var/lib/flatpak/exports/share:/usr/local/share:/usr/share"

nohup qs -c ii >/dev/null 2>&1 &

# 6. Notify system of color changes
dbus-send --session --dest=org.kde.kded6 /modules/colors org.kde.kcm_colors.updated || true

echo "UI Reloaded!"
