{ pkgs, ... }: {
  environment.systemPackages = with pkgs; [
    git
    vim
    wget
    curl
    bluez
    pciutils
    usbutils
    htop
    btop
  ];
}
