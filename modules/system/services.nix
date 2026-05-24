{ pkgs, ... }: {
  services.displayManager.ly.enable = true;
  services.gvfs.enable = true;
  services.geoclue2.enable = true;
  services.upower.enable = true;
  services.power-profiles-daemon.enable = true;
  services.thermald.enable = true;
  programs.dconf.enable = true;
  
  hardware.bluetooth.enable = true;
  hardware.bluetooth.powerOnBoot = true;
  services.blueman.enable = true;
  
  networking.networkmanager.enable = true;
}
