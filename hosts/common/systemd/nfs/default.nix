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
  options.systemd.nfs.enable = mkEnableOption "enable NFS server";

  config = mkIf cfg.enable {
    services.nfs.server = {
      enable = true;

      exports = ''
        /export/proxmox 10.10.30.10(rw,sync,no_subtree_check,no_root_squash) 10.10.30.20(rw,sync,no_subtree_check,no_root_squash) 10.10.30.30(rw,sync,no_subtree_check,no_root_squash)
      '';
    };

    networking.firewall.allowedTCPPorts = [
      2049
    ];

    systemd.tmpfiles.rules = [
      "d /export/proxmox 0755 root root - -"
      "d /export/proxmox/images 0775 root root - -"
      "d /export/proxmox/template 0775 root root - -"
      "d /export/proxmox/template/iso 0775 root root - -"
      "d /export/proxmox/dump 0775 root root - -"
      "d /export/proxmox/snippets 0775 root root - -"
    ];
  };
}
