{
  config,
  inputs,
  outputs,
  lib,
  pkgs,
  ...
}:

{
  imports = [
    ./hardware-configuration.nix
    ./disko-config.nix
    ./secrets.nix
  ];
  hardware.enableAllFirmware = true;
  hardware.enableRedistributableFirmware = true;
  hardware.firmware = with pkgs; [
    linux-firmware
    sof-firmware
  ];
  hardware.bluetooth.enable = true;
  boot.loader = {
    efi.canTouchEfiVariables = false;

    grub = {
      enable = true;
      efiSupport = true;
      devices = [ "nodev" ];
      efiInstallAsRemovable = true;
    };
  };
  ## --- Kernel ---
  boot.kernelPackages = pkgs.linuxPackages_latest;
  boot.kernelModules = [ "iwlwifi" ];

  ## --- Host & Time ---
  networking.hostName = "laptop-thinkpad";
  time.timeZone = "Asia/Ho_Chi_Minh";

  ## --- Locale ---
  i18n.defaultLocale = "en_US.UTF-8";
  i18n.extraLocaleSettings = {
    LC_ADDRESS = "vi_VN";
    LC_IDENTIFICATION = "vi_VN";
    LC_MEASUREMENT = "vi_VN";
    LC_MONETARY = "vi_VN";
    LC_NAME = "vi_VN";
    LC_NUMERIC = "vi_VN";
    LC_PAPER = "vi_VN";
    LC_TELEPHONE = "vi_VN";
    LC_TIME = "vi_VN";
  };

  ## --- Networking ---
  networking.networkmanager.enable = true;

  # networking.networkmanager.dns = "systemd-resolved";
  #
  # services.resolved = {
  #   enable = true;
  #   dnssec = "false";
  #
  #   # DNS=192.168.1.50
  #   extraConfig = ''
  #     # .lab domain queries đi tới CoreDNS orion
  #     Domains=~lab
  #     DNS=192.168.1.50
  #
  #     # Internet queries
  #     FallbackDNS=1.1.1.1 8.8.8.8
  #   '';
  # };
  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };
  services.libinput.enable = true;

  systemd.targets.sleep.enable = false;
  systemd.targets.suspend.enable = false;
  systemd.targets.hibernate.enable = false;
  systemd.targets.hybrid-sleep.enable = false;
  systemd.wireguard = {
    enable = true;
    endpoint = "xxxxxxxxxxxx.sn.mynetname.net";
  };

  ## --- Printing ---
  # services.printing.enable = true;

  ## --- Sound (PipeWire) ---
  services.pulseaudio.enable = false;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    pulse.enable = true;
    jack.enable = true;
    wireplumber.enable = true;
  };
  security.rtkit.enable = true;

  #   ## --- User ---
  users.mutableUsers = false;
  users.users = {
    xhuyz = {
      isNormalUser = true;
      initialPassword = "<><>";
      extraGroups = [
        "wheel"
        "networkmanager"
        "video"
        "libvirtd"
        "libvirt-dbus"
        "incus"
      ];
      packages = [ inputs.home-manager.packages.${pkgs.stdenv.hostPlatform.system}.default ];
    };
  };
  home-manager = {
    useUserPackages = true;
    extraSpecialArgs = { inherit inputs outputs; };
    users.xhuyz = import ../../home/xhuyz/${config.networking.hostName}.nix;
  };

  ## --- Unfree packages ---
  nixpkgs.config.allowUnfree = true;
  nixpkgs.config.permittedInsecurePackages = [
    "gradle-7.6.6"
    "ciscoPacketTracer8"
    "cloud-hypervisor-53.1"

  ];
  ## --- System packages ---
  environment.systemPackages = with pkgs; [
    rustdesk-flutter
    inputs.my-nixvim.packages.${stdenv.hostPlatform.system}.default
    inputs.agenix.packages.${stdenv.hostPlatform.system}.default
    inputs.HyprQuickFrame.packages.${stdenv.hostPlatform.system}.default
  ];

  ## --- SSH ---
  services.openssh = {
    enable = true;
    settings.PermitRootLogin = "yes";
  };

  ## --- Firewall ---
  networking.firewall.allowedTCPPorts = [ 22 ];
  networking.nftables.enable = true;

  ## --- Sudo config ---
  security.sudo.extraRules = [
    {
      groups = [ "sudo" ];
      commands = [ "ALL" ];
    }
  ];
  xdg.portal = {
    enable = true;

    config = {
      common = {
        default = "*";
      };
    };

    extraPortals = with pkgs; [
      xdg-desktop-portal-wlr
    ];
  };
  ## --- Required for upgrades ---
  ## KDE
  services = {
    desktopManager.gnome.enable = true;
    displayManager.gdm.enable = true;
    # displayManager.sddm.wayland.enable = true;
    # Optionally enable xserver
    # xserver.enable = true;
  };

  system.stateVersion = "26.05";
}
