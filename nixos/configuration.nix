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

  users.users = {
    paperbugger = {
      isNormalUser = true;
      extraGroups = [
        "wheel"
      ];
    };
  };

  services.openssh.enable = true;

  environment.systemPackages = [
    pkgs.git
    pkgs.stow
  ];



  system.stateVersion = "26.11";
}
