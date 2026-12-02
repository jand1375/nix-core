{
  config,
  lib,
  pkgs,
  ...
}:

{
  imports = [
    # Include the results of the hardware scan.
    ./hardware-configuration.nix
    ../../packages/common.nix
    ../../modules/hyprland
    ../../modules/podman
    ../../modules/fish
    ../../modules/flatpak
  ];
  home-manager.users.nyx = {
    home.stateVersion = "26.11";
    imports = [
      ../../modules/neovim/home.nix
      ../../modules/hyprland/home.nix
      ../../modules/yazi/home.nix
      ../../modules/kitty/home.nix
      ../../modules/bash/home.nix
      ../../modules/rclone/home.nix
    ];
  };

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  networking.hostName = "m910q";
  networking.networkmanager.enable = true;

  users.users.root = {
    initialPassword = "nixos";
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIK4LGh5VDbdRJZPDjhdUAMtFOuM5QCcpo/hJ9l9HbxYQ"
    ];
  };

  users.mutableUsers = true;
  nixpkgs.config.allowUnfree = true;

  environment.systemPackages = with pkgs; [
    wireplumber
    pulsemixer
    ipmitool

  ];

  services.openssh = {
    enable = true;
    settings.PermitRootLogin = "yes";
    settings.PasswordAuthentication = true;
  };

  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];
  # SOUND
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  programs.wireshark = {
    enable = true;
    package = pkgs.wireshark;
  };

  system.stateVersion = "26.11";
}
