{ pkgs, ... }: {
  home.packages = [
    # PACKAGES_START
    pkgs.vesktop
    pkgs.kdePackages.ark
    pkgs.vscode-fhs
    pkgs.gemini-cli
    pkgs.fish
    pkgs.nodejs
    pkgs.fastfetch
    # PACKAGES_END
  ];
}
