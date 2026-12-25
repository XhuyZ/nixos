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

    ## ip a to show which interfaces
    networking.interfaces.enp1s0 = {
      ipv4.addresses = [
        {
          address = "10.10.30.35";
          prefixLength = 24;
        }
      ];
    };
    # networking.interfaces.enp1s0 = {
    #   ipv4.addresses = [
    #     {
    #       address = "192.168.1.20";
    #       prefixLength = 24;
    #     }
    #   ];
    # };
    ## open module
    # networking.interfaces.enp3s0 = {
    #   ipv4.addresses = [
    #     {
    #       address = "192.168.10.1";
    #       prefixLength = 24;
    #     }
    #   ];
    # };

    networking.defaultGateway = "10.10.30.1";

    networking.nameservers = [
      # "127.0.0.1"
      "1.1.1.1"
      "8.8.8.8"
    ];
    # networking.networkmanager.dns = "none";
    networking.networkmanager.enable = true;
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
