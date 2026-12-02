# RCLONE: mounts OneDrive at ~/OneDrive when you log in
{ pkgs, ... }: # this module only needs pkgs

{
  # install rclone for your user
  home.packages = [ pkgs.rclone ];

  # a user service that keeps OneDrive mounted
  systemd.user.services.onedrive = {
    Unit.Description = "Mount OneDrive with rclone";

    Service = {
      # create the folder if it doesn't exist yet
      ExecStartPre = "${pkgs.coreutils}/bin/mkdir -p %h/OneDrive";
      # mount the "onedrive" remote; full cache mode keeps apps happy
      ExecStart = "${pkgs.rclone}/bin/rclone mount onedrive: %h/OneDrive --vfs-cache-mode full";
      # unmount cleanly when the service stops
      ExecStop = "/run/wrappers/bin/fusermount3 -u %h/OneDrive";
      # NixOS keeps fusermount3 (needed by rclone mount) here
      Environment = [ "PATH=/run/wrappers/bin" ];
      # if it crashes (e.g. no network yet), try again
      Restart = "on-failure";
      RestartSec = 10;
    };

    # start it automatically when you log in
    Install.WantedBy = [ "default.target" ];
  };
}
