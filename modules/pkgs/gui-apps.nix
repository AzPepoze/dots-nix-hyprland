{ pkgs, ... }: {
  home.packages = with pkgs; [
    firefox
    vesktop
    vscode-fhs
    kdePackages.dolphin
    kdePackages.ark
    mission-center
  ];
}
