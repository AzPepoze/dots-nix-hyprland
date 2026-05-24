{ pkgs, lib, config, inputs, ... }:

{
  imports = [
    ./user-packages.nix
  ];

  home.stateVersion = "26.05";

  # Add Zen Browser from the flake input
  home.packages = [
    inputs.zen-browser.packages."${pkgs.stdenv.hostPlatform.system}".default
  ];

  # Force Qt apps to use KDE theme and identify as KDE session
  home.sessionVariables = {
    QT_QPA_PLATFORMTHEME = lib.mkForce "kde";
    XDG_CURRENT_DESKTOP = lib.mkForce "Hyprland:KDE";
    # Ensure gsettings can find its schemas
    XDG_DATA_DIRS = "$XDG_DATA_DIRS:${pkgs.gsettings-desktop-schemas}/share/gsettings-schemas/${pkgs.gsettings-desktop-schemas.name}";
  };

  # Direct dconf settings to fix the theme persistence
  dconf.settings = {
    "org/gnome/desktop/interface" = {
      color-scheme = "prefer-dark";
    };
  };

  programs.illogical-impulse = {
    enable = true;
    dotfiles = {
      fish.enable = true;
      kitty.enable = true;
      starship.enable = true;
          
    };
  };

  home.activation = {
    patchIllogicalImpulse = lib.hm.dag.entryAfter ["writeBoundary"] ''
      target="$HOME/.config/quickshell/ii/scripts/colors/generate_colors_material.py"
      if [ -f "$target" ]; then
        if ! grep -q "material_colors.get('primary_paletteKeyColor'" "$target"; then
          echo "Patching color generation script..."
          sed -i "s/material_colors\['primary_paletteKeyColor'\]/material_colors.get('primary_paletteKeyColor', material_colors.get('primaryPaletteKeyColor'))/g" "$target"
        fi
      fi
    '';
  };

  # Disable foot if it's being enabled by a module
  programs.foot.enable = false;

  # 2026 Arch-like shortcuts with nix- prefix ONLY
  programs.fish = {
    functions = {
      nix-patch-dots = {
        body = ''
          set target "$HOME/.config/quickshell/ii/scripts/colors/generate_colors_material.py"
          if test -f "$target"
            if not grep -q "material_colors.get('primary_paletteKeyColor'" "$target"
              echo "Patching color generation script..."
              sed -i "s/material_colors\['primary_paletteKeyColor'\]/material_colors.get('primary_paletteKeyColor', material_colors.get('primaryPaletteKeyColor'))/g" "$target"
            end
          end
        '';
      };
      
      nix-reload-ui = {
        body = ''
          if test -n "$HYPRLAND_INSTANCE_SIGNATURE"
            echo "Applying patch and reloading UI..."
            nix-patch-dots
            
            echo "Force-reloading QuickShell and Hyprland..."
            # Kill everything related to qs and quickshell
            pkill -9 -f ".qs-wrapped" 2>/dev/null
            pkill -9 -f "quickshell" 2>/dev/null
            pkill -9 -f "qs -c" 2>/dev/null
            pkill -9 -f "ydotool" 2>/dev/null
            
            # Start kded6 if not running
            if not pgrep -x kded6 >/dev/null
              echo "Starting kded6..."
              kded6 &
              disown
            end

            # Reload Hyprland
            hyprctl reload 2>/dev/null
            
            # Start fresh QuickShell
            sleep 0.5
            set -x qsConfig ii
            nohup /etc/profiles/per-user/$USER/bin/qs -c ii >/dev/null 2>&1 &
            disown
            
            # Force KDE theme refresh
            dbus-send --session --dest=org.kde.kded6 /modules/colors org.kde.kcm_colors.updated 2>/dev/null
            
            echo "UI reload complete."
          else
            echo "Not in a Hyprland session, skipping reload."
          end
        '';
      };

      nix-install = {
        body = ''
          set pkg $argv[1]
          if test -z "$pkg"
            echo "Usage: nix-install <package-name>"
            return 1
          end
          if grep -q "pkgs.$pkg\$" /etc/nixos/user-packages.nix
            echo "Package $pkg is already installed!"
            return 0
          end
          echo "Adding $pkg to user-packages.nix..."
          sudo sed -i "/# PACKAGES_START/a \    pkgs.$pkg" /etc/nixos/user-packages.nix
          if nh os switch
            fish -c "nix-reload-ui"
          end
        '';
      };

      nix-uninstall = {
        body = ''
          set pkg $argv[1]
          if test -z "$pkg"
            echo "Usage: nix-uninstall <package-name>"
            return 1
          end
          if not grep -q "pkgs.$pkg\$" /etc/nixos/user-packages.nix
            echo "Package $pkg is not in your configuration."
            return 1
          end
          echo "Removing $pkg from user-packages.nix..."
          sudo sed -i "/pkgs.$pkg\$/d" /etc/nixos/user-packages.nix
          if nh os switch
            fish -c "nix-reload-ui"
          end
        '';
      };
    };
    
    shellAliases = {
      nix-update = "nh os switch && fish -c 'nix-reload-ui'";
      nix-search = "nix-search";
    };
  };
}
