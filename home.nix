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
  #  "fastfetch/config.jsonc".source = ./dotfiles/fastfetch/config.jsonc;
  };

  programs.illogical-impulse = {
    enable = true;
    dotfiles = {
      fish.enable = true;
      kitty.enable = true;
      starship.enable = true;
    };
  };

  # xdg.configFile."kitty/kitty.conf".text = 
  #   let
  #     addConfigPath = ./. + "/dotfiles/kitty/kitty<add>.conf";
  #   in
  #     lib.mkAfter (if builtins.pathExists addConfigPath then builtins.readFile addConfigPath else "");

  programs.foot.enable = false;
}
