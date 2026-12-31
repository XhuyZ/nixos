{
  config,
  lib,
  pkgs,
  ...
}:

with lib;

let
  cfg = config.systemd.webvirtcloud;

  webvirtcloudSource = "/var/lib/webvirtcloud/source";

in
{
  options.systemd.webvirtcloud.enable = mkEnableOption "enable WebVirtCloud";

  config = mkIf cfg.enable {

    ## --- Container Runtime ---
    virtualisation.podman.enable = true;

    environment.systemPackages = with pkgs; [
      podman
      git
    ];

    ## --- Persistent Volumes ---
    systemd.tmpfiles.rules = [
      "d /var/lib/webvirtcloud 0755 root root -"
      "d /var/lib/webvirtcloud/source 0755 root root -"
    ];

    ## --- WebVirtCloud Service ---
    systemd.services.webvirtcloud = {

      description = "WebVirtCloud KVM Management Panel";

      wantedBy = [ "multi-user.target" ];

      after = [
        "network-online.target"
      ];

      wants = [
        "network-online.target"
      ];

      path = with pkgs; [
        coreutils
        git
        podman
      ];

      ## --- Build Official Image ---
      preStart = ''
        if [ ! -d "${webvirtcloudSource}/.git" ]; then
          git clone --depth 1 \
            https://github.com/retspen/webvirtcloud.git \
            "${webvirtcloudSource}"
        fi

        podman volume create webvirtcloud-data
        podman volume create webvirtcloud-ssh
        podman volume create webvirtcloud-pki
        podman volume create webvirtcloud-backups

        podman build \
          --tag localhost/webvirtcloud:latest \
          "${webvirtcloudSource}"
      '';

      ## --- Run Container ---
      serviceConfig = {

        Type = "simple";

        ExecStart = ''
          ${pkgs.podman}/bin/podman run \
            --rm \
            --replace \
            --name webvirtcloud \
            --publish 127.0.0.1:8088:80 \
            --volume webvirtcloud-data:/srv/webvirtcloud/data \
            --volume webvirtcloud-ssh:/var/www/.ssh \
            --volume webvirtcloud-pki:/var/www/.pki \
            --volume webvirtcloud-backups:/srv/webvirtcloud/backups \
            --env TZ=Asia/Ho_Chi_Minh \
            --env ALLOWED_HOSTS=localhost,127.0.0.1,webvirtcloud.lab,10.10.30.35 \
            localhost/webvirtcloud:latest
        '';

        ExecStop = "-${pkgs.podman}/bin/podman stop --time 95 webvirtcloud";

        Restart = "always";
        RestartSec = "5s";

        TimeoutStartSec = "infinity";
        TimeoutStopSec = "110s";

      };
    };
  };
}
