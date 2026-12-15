{ pkgs, ... }:

{
  imports = [ ./hardware-configuration.nix ];

  fileSystems."/mnt/games" = {
    device = "/dev/disk/by-label/games";
    fsType = "ext4";
    options = [ "nofail" ];
  };

  fileSystems."/mnt/backups" = {
    device = "/dev/disk/by-label/backups";
    fsType = "ntfs3";
    options = [ "nofail" "uid=1000" "gid=100" "fmask=137" "dmask=027" ];
  };

  boot.loader = {
    systemd-boot = {
      enable = true;
      configurationLimit = 20;
    };
    efi.canTouchEfiVariables = true;
  };

  networking.hostName = "hephaestus";
  time.timeZone = "America/New_York";
  i18n = {
    defaultLocale = "en_US.UTF-8";
    extraLocaleSettings = {
      LC_TIME = "en_DK.UTF-8";
    };
  };

  services.desktopManager.plasma6.enable = true;
  services.displayManager.plasma-login-manager.enable = true;

  networking.networkmanager.enable = true;

  users.users = {
    paperbugger = {
      isNormalUser = true;
      extraGroups = [
        "wheel"
        "networkmanager"
      ];
    };
  };

  services.openssh.enable = true;

  nixpkgs.config.allowUnfree = true;
  environment.systemPackages = [
    pkgs.git
    pkgs.stow
    pkgs.librewolf
    pkgs.discord
    pkgs.emacs-pgtk # pgtk is for wayland
    pkgs.pocket-casts
  ];

  # this enables some extra hardware integration and compatibility settings that you don't get with just pkgs.steam
  programs.steam.enable = true;

  nix.gc.automatic = true;
  nix.gc.dates = "weekly";
  nix.gc.persistent = true;
  nix.gc.options = "--delete-older-than 30d";

  nix.optimise.automatic = true;
  nix.optimise.dates = "weekly";

  system.autoUpgrade.enable = true;
  system.autoUpgrade.dates = "weekly";
  system.autoUpgrade.operation = "boot";

  system.stateVersion = "26.11";
}
