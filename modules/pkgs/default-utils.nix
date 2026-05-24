{ pkgs, ... }: {
  home.packages = with pkgs; [
    # Default Utilities
    # PACKAGES_START
    pkgs.nwg-displays
    gemini-cli
    nwg-displays
    fastfetch
    kitty
    grim
    slurp
    wl-clipboard
    awww
    # PACKAGES_END
  ];
}
