#!/usr/bin/env bash

# Exit on error
set -e

echo "Starting NixOS Configuration Install/Update..."

# Check if running on NixOS
if [ ! -f /etc/NIXOS ]; then
    echo "Error: This script is intended to be run on NixOS."
    exit 1
fi

# Get the directory where the script is located
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
cd "$SCRIPT_DIR"

# GPU Selection
echo "Select your GPU:"
echo "1) AMD"
echo "2) Intel"
echo "3) NVIDIA"
read -p "Enter choice [1-3]: " gpu_choice

case $gpu_choice in
    1)
        cp modules/hardware/gpu/amd.nix modules/hardware/gpu/selected.nix
        echo "Selected AMD GPU."
        ;;
    2)
        cp modules/hardware/gpu/intel.nix modules/hardware/gpu/selected.nix
        echo "Selected Intel GPU."
        ;;
    3)
        cp modules/hardware/gpu/nvidia.nix modules/hardware/gpu/selected.nix
        echo "Selected NVIDIA GPU."
        ;;
    *)
        echo "Invalid choice, keeping current selection."
        ;;
esac

echo "Applying configuration from $SCRIPT_DIR..."

# Check if nh is installed
if ! command -v nh &> /dev/null; then
    echo "nh not found, using nixos-rebuild..."
    sudo nixos-rebuild switch --flake .#nixos
else
    echo "Using nh to switch configuration..."
    nh os switch .
fi

# Reload UI if in Hyprland
if [ -n "$HYPRLAND_INSTANCE_SIGNATURE" ]; then
    echo "Reloading Hyprland UI..."
    
    # Patch the color script if needed
    target="$HOME/.config/quickshell/ii/scripts/colors/generate_colors_material.py"
    if [ -f "$target" ]; then
        if ! grep -q "material_colors.get('primary_paletteKeyColor'" "$target"; then
            echo "Patching color generation script..."
            sed -i "s/material_colors\['primary_paletteKeyColor'\]/material_colors.get('primary_paletteKeyColor', material_colors.get('primaryPaletteKeyColor'))/g" "$target"
        fi
    fi

    # Force reload UI
    pkill -9 -f ".qs-wrapped" || true
    pkill -9 -f "quickshell" || true
    pkill -9 -f "qs -c" || true
    
    hyprctl reload || true
    
    # Restart QuickShell
    export qsConfig=ii
    # Fix XDG_DATA_DIRS for Quickshell
    export XDG_DATA_DIRS="$HOME/.local/share:$HOME/.nix-profile/share:/etc/profiles/per-user/$USER/share:/run/current-system/sw/share:$HOME/.local/share/flatpak/exports/share:/var/lib/flatpak/exports/share:/usr/local/share:/usr/share"
    nohup qs -c ii >/dev/null 2>&1 &
    
    echo "UI Reloaded!"
fi

echo "Done! Your NixOS system is up to date."
