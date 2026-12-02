{ config, pkgs, ... }:
{
  services.flatpak.enable = true;
  services.flatpak.remotes = [
    {
      name = "flathub";
      location = "https://dl.flathub.org/repo/flathub.flatpakrepo";
    }
  ];
  services.flatpak.packages = [
    "com.spotify.Client"
    "com.vivaldi.Vivaldi"
    "org.remmina.Remmina"
    "org.keepassxc.KeePassXC"
  ];
  # DELETES ANY IMPERATIVE FLATPAKS ON REBUILD
  services.flatpak.uninstallUnmanaged = true;
  services.flatpak.overrides = {
    "com.vivaldi.Vivaldi".Context.filesystems = [ "~/OneDrive" ];
  };

}
