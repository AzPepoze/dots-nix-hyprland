{ config, lib, pkgs, ... }:

{
  imports = [
    ./hardware-configuration.nix
    ./modules/system/boot.nix
    ./modules/system/services.nix
    ./modules/pkgs/core.nix
    ./modules/hardware/gpu/selected.nix
  ];

  networking.hostName = "nixos";
  time.timeZone = "Asia/Bangkok";
  i18n.defaultLocale = "th_TH.UTF-8";

  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    jack.enable = true;
  };

  programs.hyprland.enable = true;
  programs.fish.enable = true;

  nix.settings = {
    experimental-features = [ "nix-command" "flakes" ];
    auto-optimise-store = true;
    builders-use-substitutes = true;
  };
  
  nixpkgs.config.allowUnfree = true;

  programs.nh = {
    enable = true;
    clean.enable = true;
    clean.extraArgs = "--keep-since 4d --keep 3";
    flake = "/home/azpepoze/dots-nix-hyprland";
  };

  fonts.packages = with pkgs; [
    rubik
    nerd-fonts.ubuntu
    nerd-fonts.jetbrains-mono
    noto-fonts
    noto-fonts-cjk-sans
  ];

  users.users.azpepoze = {
    isNormalUser = true;
    description = "azpepoze";
    initialPassword = "1234";
    extraGroups = [ "networkmanager" "wheel" "video" "lp" "bluetooth" ];
    shell = pkgs.fish;
  };

  system.stateVersion = "26.05";
}
