{
  config,
  lib,
  pkgs,
  ...
}:
with lib;
let
  cfg = config.systemd.rustdesk;
in
{
  options.systemd.rustdesk.enable = mkEnableOption "enable rustdesk";

  config = mkIf cfg.enable {
    services.rustdesk-server = {
      enable = true;
      openFirewall = true;

      signal.relayHosts = [
        "10.10.30.35"
      ];
    };
  };
}
