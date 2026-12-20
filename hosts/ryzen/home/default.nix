{ pkgs, lib, ... }:

{
  imports = [
    ../../../home/user
    ../../../home/cli
    ../../../home/gui/common
    ../../../home/gui/develop.nix
    (import ../../../home/gui/multimedia.nix {
      pkgs = pkgs;
      cudaSupport = true;
    })
  ];

  home.packages = with pkgs; [
    baidupcs-go

    qq
    wechat
    slack
    telegram-desktop
  ];

  systemd.user.services = {
    aoe-tmux = {
      Unit.Description = "tmux server for Agent of Empires";
      Service = {
        Type = "oneshot";
        RemainAfterExit = true;
        ExecStart = "${pkgs.tmux}/bin/tmux -L aoe-tmux new-session -d -s keepalive 'sleep infinity'";
        ExecStop = "${pkgs.tmux}/bin/tmux -L aoe-tmux kill-server";
      };
      Install.WantedBy = [ "default.target" ];
    };
    aoe = {
      Unit = {
        Description = "Agent of Empires daemon";
        Wants = [ "aoe-tmux.service" ];
        After = [ "aoe-tmux.service" ];
      };
      Service = {
        ExecStart = "${lib.getExe pkgs.agent-of-empires} serve --foreground --no-open --host 0.0.0.0 --port 41807 --auth token --behind-proxy --allowed-host openai.koumakan.cc --dangerously-allow-plaintext-remote";
        Restart = "on-failure";
        RestartSec = "3s";
        StandardOutput = "null";
      };
      Install.WantedBy = [ "default.target" ];
    };
  };

  programs = {
    starship.settings.hostname.style = "yellow";

    zsh = {
      initContent = "";
      shellAliases = {
        hrst = "systemctl --user restart waybar wpaperd";
      };
    };

    niri = {
      autoStart = true;
      extraConfig = ''
        // Host Specific Configurations

        // Outputs

        output "HDMI-A-1" {
            mode "3840x2160@119.88"
            scale 2.0
            position x=0 y=0
            // variable-refresh-rate
            focus-at-startup
        }

        output "DP-1" {
            mode "3840x2160@59.997"
            scale 2.0
            position x=1920 y=0
        }

        // Named workspaces

        workspace "programming1" {
            open-on-output "HDMI-A-1"
        }
        workspace "programming2" {
            open-on-output "HDMI-A-1"
        }
        workspace "browser" {
            open-on-output "DP-1"
        }
        workspace "chat" {
            open-on-output "DP-1"
        }
        workspace "fun" {
            open-on-output "DP-1"
        }


        // Miscellaneous

        spawn-sh-at-startup "sleep 3 && firefox"
        spawn-sh-at-startup "sleep 3 && wechat"
        spawn-sh-at-startup "sleep 5 && qq"
        spawn-sh-at-startup "sleep 7 && slack"
        spawn-sh-at-startup "sleep 10 && Telegram"
        spawn-sh-at-startup "sleep 8 && qqmusic"
        spawn-sh-at-startup "sleep 8 && steam"

        // Window Rules

        window-rule {
            match app-id="^firefox$"

            open-on-workspace "browser"
        }

        window-rule {
            match app-id="^wechat$"
            match app-id="^QQ$"
            match app-id=r#"^org\.telegram\.desktop$"#
            match app-id="^slack$"

            open-on-workspace "chat"
        }

        window-rule {
            match app-id="^qqmusic$"
            match app-id="^steam$"

            open-on-workspace "fun"
            default-column-width {
                proportion 0.75
            }
        }

        window-rule {
            match app-id="^wechat$"
            match app-id=r#"^org\.telegram\.desktop$"#

            block-out-from "screencast"
        }
      '';
    };
    waybar = {
      mainOutput = "DP-1";
      temperature = {
        hwmon-path-abs = [ "/sys/devices/pci0000:00/0000:00:18.3/hwmon" ];
        input-filename = "temp1_input";
      };
      settings = {
        altBar = {
          "niri/workspaces".format-icons = {
            "programming1" = " ";
            "programming2" = " ";
          };
        };
        mainBar = {
          "niri/workspaces".format-icons = {
            "browser" = "󰈹 ";
            "chat" = " ";
            "fun" = " ";
          };
        };
      };
    };

    mpv.config = lib.mkForce {
      hwdec = "nvdec";
      vo = "gpu";
      sub-auto = "fuzzy";
      save-position-on-quit = true;
      osc = "no";
      border = "no";
    };
  };

  services.mako.settings.output = "DP-1";
}
