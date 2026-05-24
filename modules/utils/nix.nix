{ pkgs, ... }: {
  programs.fish = {
    functions = {
      nix-reload-ui = {
        body = ''
          if test -n "$HYPRLAND_INSTANCE_SIGNATURE"
            bash $HOME/dots-nix-hyprland/utils/reload-ui.sh
          end
        '';
      };

      nix-install = {
        body = ''
          set pkg $argv[1]
          if test -z "$pkg"; echo "Usage: nix-install <package-name>"; return 1; end
          set -l dots_dir "$HOME/dots-nix-hyprland"
          if grep -q "pkgs.$pkg\$" "$dots_dir/modules/pkgs/default-utils.nix"; echo "Already installed!"; return 0; end
          
          sudo sed -i "/# PACKAGES_START/a \    pkgs.$pkg" "$dots_dir/modules/pkgs/default-utils.nix"
          if nh os switch; nix-reload-ui; end
        '';
      };

      nix-uninstall = {
        body = ''
          set pkg $argv[1]
          if test -z "$pkg"; echo "Usage: nix-uninstall <package-name>"; return 1; end
          set -l dots_dir "$HOME/dots-nix-hyprland"
          
          sudo sed -i "/pkgs.$pkg\$/d" "$dots_dir/modules/pkgs/default-utils.nix"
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
