# GBOOK LAPTOP HOST

{
  config,
  lib,
  pkgs,
  ...
}:
{
  imports = [
    ./hardware-configuration.nix
    ../../packages/common.nix
    ../../packages/cyber.nix
    ../../modules/hyprland
    ../../modules/podman
    ../../services/qemu
    ../../instances/xclarity
    ../../modules/fish
    ../../modules/flatpak
    ../../modules/ansible
  ];
  home-manager.users.nyx = {
    home.stateVersion = "26.11";
    imports = [
      ../../modules/hyprland/home.nix
      ../../modules/neovim/home.nix
      ../../modules/yazi/home.nix
      ../../modules/neomutt/home.nix
      ../../modules/kitty/home.nix
      ../../modules/bash/home.nix
      ../../modules/rclone/home.nix
    ];
  };

  environment.systemPackages = with pkgs; [
    brightnessctl
    alsa-utils
    alsa-tools
    wireplumber
    rot8
    prismlauncher
    pulsemixer
    ipmitool
    libcamera # `cam -l` to check the webcam is detected
    v4l-utils
  ];

  # WEBCAM (Intel IPU6 MIPI camera, mainline kernel + libcamera via PipeWire)
  # Uses linuxPackages_latest's in-tree IPU6 driver and the firmware from
  # enableRedistributableFirmware. Apps like Snapshot read it through PipeWire.
  # Nothing else to enable here: PipeWire/WirePlumber are already on and
  # nyx is already in the "video" group (packages/common.nix).

  programs.wireshark = {
    enable = true;
    package = pkgs.wireshark;
  };

  console = {
    enable = true;
    earlySetup = true;
    font = "ter-i32b";
    packages = with pkgs; [ terminus_font ];
  };

  # BOOT AND KERNEL
  boot.initrd.kernelModules = [ "i915" ];
  boot.loader.systemd-boot.enable = true;
  boot.loader.systemd-boot.configurationLimit = 10;
  boot.loader.systemd-boot.extraEntries."ubuntu.conf" = ''
    title Ubuntu
    efi /EFI/ubuntu/shimx64.efi
  '';
  boot.loader.efi.canTouchEfiVariables = true;
  boot.kernelPackages = pkgs.linuxPackages_latest;
  boot.kernelParams = [
    "quiet"
    "loglevel=3"
    "systemd.show_status=true"
  ];
  boot.blacklistedKernelModules = [ "ucsi_acpi" ];

  # HARDWARE
  hardware.enableRedistributableFirmware = true;
  hardware.xpadneo.enable = true;
  hardware.steam-hardware.enable = true;
  hardware.bluetooth.enable = true;
  hardware.bluetooth.powerOnBoot = true;
  hardware.sensor.iio.enable = true;
  services.thermald.enable = true;
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };

  # NETWORKING
  networking.hostName = "gbook";
  networking.networkmanager.enable = true;

  # SOUND
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };
  # Enable touchpad support (enabled default in most desktopManager).
  services.libinput.enable = true;
  services.openssh.enable = true;
  system.stateVersion = "26.11";
}
