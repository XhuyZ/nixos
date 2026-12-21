{ config, pkgs, ... }:

{
  # Homelable - full mode
  # Orion: 10.10.30.35
  #
  # Create /etc/homelable.env before starting the containers.
  # See the setup notes accompanying this module.

  virtualisation.oci-containers.backend = "podman";

  virtualisation.podman.enable = true;

  # Persistent backend database and uploaded files.
  systemd.tmpfiles.rules = [
    "d /var/lib/homelable 0750 root root - -"
  ];

  virtualisation.oci-containers.containers = {
    homelable-backend = {
      image = "ghcr.io/pouzor/homelable-backend:latest";
      autoStart = true;
      pull = "always";

      # Host networking is intentional: ARP/MAC discovery needs L2 access.
      extraOptions = [
        "--network=host"
        "--cap-add=NET_RAW"
      ];

      environmentFiles = [
        "/etc/homelable.env"
      ];

      environment = {
        SQLITE_PATH = "/app/data/homelab.db";
        CORS_ORIGINS = "[\"http://10.10.30.35:3000\"]";

        # Adjust these CIDRs to the VLANs you want Homelable to scan.
        SCANNER_RANGES = "[\"10.10.10.0/24\",\"10.10.20.0/24\",\"10.10.30.0/24\",\"10.10.40.0/24\",\"10.10.50.0/24\"]";
      };

      volumes = [
        "/var/lib/homelable:/app/data"
      ];
    };

    homelable-frontend = {
      image = "ghcr.io/pouzor/homelable-frontend:latest";
      autoStart = true;
      pull = "always";

      dependsOn = [
        "homelable-backend"
      ];

      ports = [
        "10.10.30.35:3000:80"
      ];

      # Podman provides host.containers.internal for reaching the host.
      environment = {
        BACKEND_UPSTREAM = "host.containers.internal:8000";
      };
    };

    homelable-mcp = {
      image = "ghcr.io/pouzor/homelable-mcp:latest";
      autoStart = true;
      pull = "always";

      dependsOn = [
        "homelable-backend"
      ];

      ports = [
        "10.10.30.35:8001:8001"
      ];

      environmentFiles = [
        "/etc/homelable.env"
      ];

      environment = {
        BACKEND_URL = "http://host.containers.internal:8000";
      };
    };
  };

  # The backend uses host networking and listens on TCP/8000.
  # Permit access from the local homelab network so frontend/MCP can reach it.
  # Restrict this further with your firewall rules if needed.
  networking.firewall.allowedTCPPorts = [
    8000
  ];
}
