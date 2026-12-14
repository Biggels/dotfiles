{ pkgs, ... }:

{
  imports = [ ./hardware-configuration.nix ];

  boot.loader = {
    systemd-boot.enable = true;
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
    pkgs.steam
    pkgs.emacs-pgtk # pgtk is for wayland
    pkgs.pocket-casts
  ];

  system.stateVersion = "26.11";
}
