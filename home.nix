{ pkgs, lib, config, inputs, ... }:

{
  imports = [
    ./modules/pkgs/default-utils.nix
    ./modules/pkgs/gui-apps.nix
    ./modules/pkgs/dev-tools.nix
    ./modules/home/shell.nix
    ./modules/home/theming.nix
    ./modules/utils/nix.nix
  ];

  home.stateVersion = "26.05";

  home.packages = [
    inputs.zen-browser.packages."${pkgs.stdenv.hostPlatform.system}".default
  ];

  xdg.configFile = {
    "hypr/custom".source = ./dotfiles/hypr/custom;
    "kitty/kitty.conf".source = ./dotfiles/kitty/kitty.conf;
    "fastfetch/config.jsonc".source = ./dotfiles/fastfetch/config.jsonc;
  };

  programs.illogical-impulse = {
    enable = true;
    dotfiles = {
      fish.enable = true;
      kitty.enable = false;
      starship.enable = true;
    };
  };

  programs.foot.enable = false;
}
