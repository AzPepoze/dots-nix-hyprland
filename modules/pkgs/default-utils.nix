{ pkgs, ... }: {
  home.packages = with pkgs; [
    # Default Utilities
    # PACKAGES_START
    fastfetch
    kitty
    grim
    slurp
    wl-clipboard
    awww
    # PACKAGES_END
  ];
}
