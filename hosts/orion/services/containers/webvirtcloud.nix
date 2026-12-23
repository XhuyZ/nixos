{
  config,
  lib,
  ...
}:
with lib;
let
  cfg = config.systemd.webvirtcloud;
in
{
  options.systemd.webvirtcloud.enable = mkEnableOption "enable WebVirtCloud";

  config = mkIf cfg.enable {
    virtualisation.oci-containers.containers."webvirtcloud" = {
      image = "mplx/docker-webvirtcloud:latest";

      ports = [
        "127.0.0.1:8088:80"
        "127.0.0.1:6080:6080"
      ];

      volumes = [
        "/var/lib/webvirtcloud/data:/srv/webvirtcloud/data"
        "/var/lib/webvirtcloud/ssh:/var/www/.ssh"
      ];

      environment = {
        TZ = "Asia/Ho_Chi_Minh";
        PUBLIC_PORT = "80";
        VNC_HOST = "webvirtcloud.lab";
        VNC_PORT = "80";
      };
    };
  };
}
