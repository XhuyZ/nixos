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
    environment = {
      systemPackages = [
        pkgs.cockpit
        pkgs.cockpit-machines
        pkgs.libvirt-dbus
      ];
    };

    services.cockpit = {
      enable = true;
      port = 9091;
      plugins = [
        pkgs.cockpit-files
        pkgs.cockpit-podman
        pkgs.cockpit-machines
      ];
      openFirewall = true; # Please see the comments section
      settings = {
        WebService = {
          # AllowUnencrypted = true; # 2026-08-04: Not needed anymore?
          Origins = lib.mkForce "https://10.10.30.35:9091 https://cockpit.lab";
        };
      };
    };
  };
}
