{ pkgs, ... }: {
  programs.fish = {
    functions = {
      nix-reload-ui = {
        body = ''
          if test -n "$HYPRLAND_INSTANCE_SIGNATURE"
            pkill -9 -f ".qs-wrapped" 2>/dev/null
            pkill -9 -f "quickshell" 2>/dev/null
            pkill -9 -f "qs -c" 2>/dev/null
            pkill -9 -f "ydotool" 2>/dev/null
            
            if not pgrep -x kded6 >/dev/null; kded6 &; disown; end
            hyprctl reload 2>/dev/null
            
            sleep 0.5
            set -x qsConfig ii
            nohup qs -c ii >/dev/null 2>&1 &
            disown
            
            dbus-send --session --dest=org.kde.kded6 /modules/colors org.kde.kcm_colors.updated 2>/dev/null
          end
        '';
      };

      nix-install = {
        body = ''
          set pkg $argv[1]
          if test -z "$pkg"; echo "Usage: nix-install <package-name>"; return 1; end
          if grep -q "pkgs.$pkg\$" /home/azpepoze/dots-nix-hyprland/modules/pkgs/default-utils.nix; echo "Already installed!"; return 0; end
          
          sudo sed -i "/# PACKAGES_START/a \    pkgs.$pkg" /home/azpepoze/dots-nix-hyprland/modules/pkgs/default-utils.nix
          if nh os switch; nix-reload-ui; end
        '';
      };

      nix-uninstall = {
        body = ''
          set pkg $argv[1]
          if test -z "$pkg"; echo "Usage: nix-uninstall <package-name>"; return 1; end
          
          sudo sed -i "/pkgs.$pkg\$/d" /home/azpepoze/dots-nix-hyprland/modules/pkgs/default-utils.nix
          if nh os switch; nix-reload-ui; end
        '';
      };
    };
    
    shellAliases = {
      nix-update = "nh os switch && nix-reload-ui";
      nix-search = "nix-search";
    };
  };
}
