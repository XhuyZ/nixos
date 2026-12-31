{
  config,
  lib,
  pkgs,
  ...
}:

with lib;

let
  cfg = config.systemd.networking;

in
{
  options.systemd.networking.enable = mkEnableOption "enable networking";

  config = mkIf cfg.enable {

    ## --- Networking ---
    networking.hostName = "orion";
    networking.nftables.enable = true;
    networking.useDHCP = false;

    # Disable NetworkManager
    networking.networkmanager.enable = false;

    # Enable systemd-networkd
    systemd.network.enable = true;

    ## --- Linux Bridge ---
    # Create bridge interface
    systemd.network.netdevs."20-br-vlan30" = {
      netdevConfig = {
        Kind = "bridge";
        Name = "br-vlan30";
      };
    };

    # Attach physical NIC to bridge
    systemd.network.networks."30-enp1s0" = {
      matchConfig.Name = "enp1s0";

      networkConfig = {
        Bridge = "br-vlan30";
        LinkLocalAddressing = "no";
      };
    };

    # Configure host IP on bridge
    systemd.network.networks."40-br-vlan30" = {
      matchConfig.Name = "br-vlan30";

      address = [
        "10.10.30.35/24"
      ];

      networkConfig = {
        Gateway = "10.10.30.1";
        DNS = [
          "1.1.1.1"
          "8.8.8.8"
        ];
      };
    };

    ## --- Firewall ---
    networking.firewall = {
      allowedTCPPorts = [
        # HTTP / DNS
        80
        53

        # SSH
        22

        # Open WebUI
        11111

        # Prometheus
        9090

        # Grafana
        3000

        # n8n
        5678

        # PostgreSQL
        5432

        # NFS / RPC
        111
        2049
        20048
      ];

      allowedUDPPorts = [
        # RPC / NFS
        111
        20048
      ];
    };

  };
}
