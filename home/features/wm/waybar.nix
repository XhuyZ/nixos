{
  config,
  lib,
  pkgs,
  ...
}:
with lib;
let
  cfg = config.features.wm.waybar;
in
{
  options.features.wm.waybar.enable = mkEnableOption "waybar";

  config = mkIf cfg.enable {
    home.packages = with pkgs; [
      networkmanager_dmenu
      pw-volume
      pavucontrol
      grim
      slurp
      satty
    ];

    programs.waybar = {
      enable = true;
      systemd.enable = true;

      style = ''
        * {
          border: none;
          border-radius: 0;
          font-family: "Fira Code";
          font-size: 16px;
          min-height: 0;
          color: @color7;
        }

        window#waybar {
          background-color: transparent;
        }

        #workspaces button:first-child {
          border-left: 0;
        }

        #workspaces button {
          padding-left: 10px;
          padding-right: 10px;
          background-color: @color5;
          color: inherit;
          font-weight: 600;
        }

        #workspaces button.focused {
          background: @color10;
          color: inherit;
        }

        #pulseaudio,
        #cpu,
        #battery,
        #memory,
        #clock,
        #network,
        #custom-screenshot {
          padding-left: 8px;
          padding-right: 8px;
          background-color: @color10;
          color: inherit;
          font-weight: 600;
          border-radius: 0;
        }
      '';

      settings = {
        mainBar = {
          layer = "top";
          position = "top";
          height = 30;
          spacing = 0;

          "modules-left" = [
            "ext/workspaces"
          ];

          "modules-center" = [
            "dwl/window"
          ];

          "modules-right" = [
            "cpu"
            "memory"
            "pulseaudio"
            "network"
            "battery"
            "custom/screenshot"
            "clock"
          ];

          "ext/workspaces" = {
            format = "{icon}";
            "ignore-hidden" = true;
            "on-click" = "activate";
            "on-click-right" = "deactivate";
            "sort-by-id" = true;
          };

          "dwl/window" = {
            format = "{title}";
            "max-length" = 50;
          };

          "battery" = {
            format = "{capacity}% {icon}";
            "format-icons" = [ "⚡︎" ];
          };

          "clock" = {
            format = "{:%d-%m-%Y %H:%M}";
            "tooltip-format" = "{:%Y-%m-%d}";
          };

          "cpu" = {
            format = "{icon0} {icon1} {icon2} {icon3}";
            "format-icons" = [
              "▁"
              "▂"
              "▃"
              "▄"
              "▅"
              "▆"
              "▇"
              "█"
            ];
          };

          "network" = {
            "format-wifi" = " ";
            "format-ethernet" = "󰈀 ";
            "format-disconnected" = "󰖪 ";
            tooltip = true;
            "on-click" = "nm-connection-editor";
          };

          "memory" = {
            format = "Mem:{percentage}%";
          };

          "pulseaudio" = {
            format = "Vol: {volume}%";
            "on-click" = "pavucontrol";
            "on-click-right" = "pw-volume mute";
          };

          "custom/screenshot" = {
            format = "{icon}";
            "on-click" = "grim -g \"$(slurp)\" - | satty --filename -";
            "format-icons" = [ "⎙" ];
            tooltip = false;
          };
        };
      };
    };
  };
}
