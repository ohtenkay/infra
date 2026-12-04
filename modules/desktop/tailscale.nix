{
  flake.modules.nixos.tailscale-desktop =
    { config, lib, ... }:
    {
      services.tailscale = {
        enable = true;
        extraSetFlags = [ "--operator=ondrej" ];
      };

      home-manager.users.ondrej.systemd.user.services.tailscale-systray = {
        Unit = {
          Description = "Tailscale system tray";
          After = [ "graphical-session.target" ];
          PartOf = [ "graphical-session.target" ];
        };
        Service = {
          ExecStart = "${lib.getExe config.services.tailscale.package} systray";
          Restart = "on-failure";
        };
        Install.WantedBy = [ "graphical-session.target" ];
      };
    };
}
