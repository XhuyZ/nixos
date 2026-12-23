{
  config,
  lib,
  pkgs,
  ...
}:
with lib;
let
  cfg = config.systemd.cockpit;
in
{
  options.systemd.cockpit.enable = mkEnableOption "enable cockpit";

  config = mkIf cfg.enable {
    services.cockpit = {
      enable = true;
      port = 9091;

      plugins = [
        pkgs.cockpit-files
        pkgs.cockpit-podman
        pkgs.cockpit-machines
      ];

      openFirewall = true;

      settings = {
        WebService = {
          Origins = lib.mkForce "https://10.10.30.35:9091 https://cockpit.lab";
        };
      };
    };
  };
}
