{
  pkgs,
  lib,
  ...
}:

{
  home.packages = with pkgs; [
    (lib.hiPrio pkgs.uutils-coreutils-noprefix)

    comma
    prettyping
    trash-cli
    xh
    rsync
    (pass-nodmenu.withExtensions (ext: [ ext.pass-otp ]))
  ];

  home.sessionVariables = {
    COMMA_PICKER = "fzf";
  };

  # rsync
  programs.zsh.shellAliases.rsync =
    let
      excludeFile = pkgs.writeText "rsync-exclude" ''
        .ccache/
        .direnv/
        .shell/
        .pi/
        bazel-*/
        build*/
        dist*/
        node_modules/
        pkg*/
        target*/
        .envrc
        .git
        .DS_Store
      '';
    in
    "rsync -avP --delete --exclude-from=${excludeFile}";

  programs.fzf = {
    enable = true;
  };

  programs = {
    bat = {
      enable = true;
      extraPackages = [ ];
      config = {
        theme = "OneHalfDark";
        pager = "less -RF";
      };
    };

    eza = {
      enable = true;
      git = true;
      icons = "auto";
    };

    fd = {
      enable = true;
    };

    ripgrep = {
      enable = true;
    };

    tmux = {
      enable = true;
      extraConfig = ''
        set -g status off
        set -g allow-passthrough on
        set -g extended-keys on
        set -g extended-keys-format csi-u

        unbind -a
        set -g prefix None
        bind-key -n 'C-\' detach-client
      '';
    };

    direnv = {
      enable = true;
      nix-direnv.enable = true;
      config = {
        warn_timeout = 0;
      };
    };

  };

  programs.starship = {
    enable = true;
    settings = {
      scan_timeout = 1000;
      command_timeout = 1000;
      format = "$hostname $directory $character";
      right_format = lib.concatStrings [
        "$jobs"
        "$cmd_duration"
        "$python"
        "$nix_shell"
        "$git_branch"
        "$git_commit"
        "$git_state"
        "$git_metrics"
        "$git_status"
        "$time"
      ];

      hostname = {
        format = "[$ssh_symbol]($style)";
        # style = "";
        ssh_only = true;
        ssh_symbol = "☆ ";
      };
      directory = {
        format = "[$path]($style)[$read_only]($read_only_style)";
        style = "yellow";
        read_only = "";
        truncation_length = 2;
        fish_style_pwd_dir_length = 1;
      };
      jobs = {
        symbol = "♦ ";
      };
      cmd_duration = {
        format = "[ $duration]($style) ";
      };
      python = {
        format = "[$symbol]($style) ";
        symbol = "🐍";
        detect_extensions = [ ];
        detect_files = [ ];
      };
      nix_shell = {
        format = "[$state]($style) ";
        heuristic = true;
        impure_msg = "󰼩 ";
        pure_msg = "󱩰 ";
        unknown_msg = "󰜗 ";
      };
      git_branch = {
        format = "[$symbol$branch(:$remote_branch)]($style) ";
      };
      time = {
        disabled = false;
        format = "[$time]($style)";
        style = "purple";
      };
    };
  };

  services.gpg-agent = {
    enable = true;
    pinentry.package = pkgs.pinentry-curses;
    defaultCacheTtl = 604800; # default unlock time: 1 week
    maxCacheTtl = 2147483647; # never timeout
  };

}
