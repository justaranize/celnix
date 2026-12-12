{ config, pkgs, ... }:
{
  imports = [ ./hardware-configuration.nix ];

  # Boot (UEFI)
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.loader.systemd-boot.configurationLimit = 5;

  # LTS kernel (NixOS default), no surprises
  boot.kernelPackages = pkgs.linuxPackages;

  # RAM: 4GB is tight. zram is used first, the swap partition is the backup.
  zramSwap.enable = true;
  zramSwap.algorithm = "zstd";
  boot.kernel.sysctl."vm.swappiness" = 100;

  # SSD
  services.fstrim.enable = true;

  networking.hostName = "celnix";
  networking.networkmanager.enable = true;
  time.timeZone = "Asia/Jakarta";   # CHANGE ME
  i18n.defaultLocale = "en_US.UTF-8";

  # Intel HD 500 graphics
  hardware.graphics.enable = true;
  hardware.graphics.extraPackages = with pkgs; [ intel-media-driver ];

  # Minimal Plasma 6, Wayland
  services.desktopManager.plasma6.enable = true;
  services.displayManager.sddm.enable = true;
  services.displayManager.sddm.wayland.enable = true;
  environment.plasma6.excludePackages = with pkgs.kdePackages; [
    elisa kate khelpcenter okular gwenview oxygen
  ];

  # Audio
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    pulse.enable = true;
  };
  security.rtkit.enable = true;

  # Laptop
  services.thermald.enable = true;
  services.power-profiles-daemon.enable = true;
  services.libinput.enable = true;

  # Steam
  programs.steam.enable = true;

  users.users.youruser = {   # CHANGE ME
    isNormalUser = true;
    extraGroups = [ "wheel" "networkmanager" "video" ];
  };

  environment.systemPackages = with pkgs; [ git nano firefox ];

  # Set it and forget it
  nix.settings.auto-optimise-store = true;
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 14d";
  };
  nixpkgs.config.allowUnfree = true;

  system.stateVersion = "26.11";
}
