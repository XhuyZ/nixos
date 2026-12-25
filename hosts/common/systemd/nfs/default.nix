{
  config,
  lib,
  pkgs,
  ...
}:

with lib;

let
  cfg = config.systemd.nfs;

in
{
  options.systemd.nfs = {
    enable = mkEnableOption "enable NFS server";

    exportPath = mkOption {
      type = types.str;
      default = "/export/proxmox";
      description = "NFS export directory";
    };

    allowedClients = mkOption {
      type = types.listOf types.str;
      default = [
        "10.10.30.10"
        "10.10.30.20"
        "10.10.30.30"
      ];
      description = "Allowed NFS clients";
    };
  };

  config = mkIf cfg.enable {
    services.nfs.server = {
      enable = true;

      exports = ''
        ${cfg.exportPath} ${
          concatMapStringsSep " " (ip: "${ip}(rw,sync,no_subtree_check)") cfg.allowedClients
        }
      '';
    };

    networking.firewall.allowedTCPPorts = [
      2049
    ];

    systemd.tmpfiles.rules = [
      "d ${cfg.exportPath} 0770 root root - -"
    ];
  };
}
