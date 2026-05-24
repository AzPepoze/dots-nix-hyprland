{ pkgs, ... }: {
  home.packages = with pkgs; [
    bun
    nodejs
    fd
    
    nix-output-monitor
    nvd
    comma
    nix-search-cli
    cachix
  ];
}
