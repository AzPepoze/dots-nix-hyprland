{ config, lib, pkgs, ... }:

{
  imports =
    [
      ./hardware-configuration.nix
    ];

  # Bootloader
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  networking.hostName = "nixos";

  time.timeZone = "Asia/Bangkok";
  i18n.defaultLocale = "en_US.UTF-8";

  # Enable Hyprland
  programs.hyprland.enable = true;

  # Enable 'ly' Display Manager
  services.displayManager.ly.enable = true;

  # Required services
  services.geoclue2.enable = true; 
  networking.networkmanager.enable = true;
  services.gvfs.enable = true;
  services.upower.enable = true;
  services.power-profiles-daemon.enable = true;
  services.thermald.enable = true; 
  programs.dconf.enable = true; # Critical for gsettings and theme persistence

  # Bluetooth support
  hardware.bluetooth.enable = true;
  hardware.bluetooth.powerOnBoot = true;
  services.blueman.enable = true;

  # Modern 2026 Helpers
  programs.nh = {
    enable = true;
    clean.enable = true;
    clean.extraArgs = "--keep-since 4d --keep 3";
    flake = "/etc/nixos";
  };

  # Recommended fonts
  fonts.packages = with pkgs; [
    rubik
    nerd-fonts.ubuntu
    nerd-fonts.jetbrains-mono
  ];

  # Graphics
  hardware.graphics.enable = true;
  services.xserver.videoDrivers = [ "amdgpu" ];

  # Sound
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    jack.enable = true;
  };

  # User account
  users.users.azpepoze = {
    isNormalUser = true;
    description = "azpepoze";
    initialPassword = "1234";
    extraGroups = [ "networkmanager" "wheel" "video" "lp" "bluetooth" ];
    packages = with pkgs; [
      git
      vim
      wget
      curl
      kitty
      firefox
      ags
      bun
      dart-sass
      fd
      btop
      grim
      slurp
      wl-clipboard
      awww 
      kdePackages.dolphin
      kdePackages.plasma-workspace
      kdePackages.kconfig
      kdePackages.kded
      mission-center
      
      # GSettings and Theming
      gsettings-desktop-schemas
      glib
      
      # The Power-User Suite
      nix-output-monitor
      nvd
      comma
      nix-search-cli
      cachix
    ];
  };

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;
  nix.settings = {
    experimental-features = [ "nix-command" "flakes" ];
    max-jobs = "auto";
    cores = 0;
  };

  environment.systemPackages = with pkgs; [
    git
    vim
    wget
    bluez
  ];

  system.stateVersion = "26.05"; 
}
