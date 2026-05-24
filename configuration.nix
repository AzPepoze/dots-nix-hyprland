{ config, lib, pkgs, ... }:

{
  imports = [
    ./hardware-configuration.nix
    ./modules/system/boot.nix
    ./modules/system/services.nix
    ./modules/pkgs/core.nix
  ];

  networking.hostName = "nixos";
  time.timeZone = "Asia/Bangkok";
  i18n.defaultLocale = "en_US.UTF-8";

  hardware.graphics.enable = true;
  services.xserver.videoDrivers = [ "amdgpu" ];
  
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    jack.enable = true;
  };

  programs.hyprland.enable = true;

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
