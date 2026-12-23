{
  config,
  lib,
  pkgs,
  ...
}:
with lib;
let
  cfg = config.systemd.wireguard;
in
{
  options.systemd.wireguard = {
    enable = mkEnableOption "enable wireguard";

    privateKeyFile = mkOption {
      type = types.str;
      default = "";
      description = "WireGuard private key file";
    };

    endpoint = mkOption {
      type = types.str;
      default = "";
      description = "MikroTik public IP or DDNS endpoint";
    };
  };

  config = mkIf cfg.enable {
    networking.wg-quick.interfaces.wg-home = {
      address = [
        "10.10.99.2/32"
      ];

      privateKeyFile = cfg.privateKeyFile;

      peers = [
        {
          publicKey = "d+zVLRdGHfky7H3rMbuYrRxgWZfICG4Wa8MiUVUD0nM=";

          endpoint = "${cfg.endpoint}:13231";

          allowedIPs = [
            "10.10.99.0/24"
            "10.10.10.0/24"
            "10.10.20.0/24"
            "10.10.30.0/24"
            "10.10.40.0/24"
            "10.10.50.0/24"
          ];

          persistentKeepalive = 25;
        }
      ];
    };
  };
}
