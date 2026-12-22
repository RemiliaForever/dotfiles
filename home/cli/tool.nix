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

    # ai tools
    pi-coding-agent
    agent-of-empires
    sculta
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

  # copilot
  home.file =
    let
      prompt = pkgs.writeText "prompt" ''
        # Response

        Write in English by default. Always reply to the user in Chinese. Keep proper nouns in their original form.

        Format replies to the user as markdown.

        # Workflow

        OS is NixOS. If a command is not available, invoke it via `nix shell nixpkgs#<package> -c <command>`.

        Before reporting a task complete, clean up incidental artifacts you generated (e.g. `nix build`'s `result` symlink, scratch files under `/tmp`). Leave alone pre-existing files, normal build outputs (`target/`, `dist/`), and outputs the user asked to keep. Ask if unsure.

        When creating a new git worktree, place it under `.pi/worktrees/` at the project root (e.g. `.pi/worktrees/<name>`).

        Use `bg_run` instead of `bash` for long-running shell tasks, such as builds, test suites, dev servers, and large file transfers. Set `isAgent: false` and default to `surviveReload: true` to preserve ordinary shell tasks across an in-process Pi `/reload`. Do not use `nohup` or `setsid` to detach tasks, as this prevents tracking.

        Use `pi-subagents` for all delegated agent work. Do not launch agents through `pi-background-tasks` (`bg_run` with `isAgent: true`, `bg_delegate`, `bg_run_pi_attested`, or Fusion workflows).

        When using `todo`, mark each task `in_progress` before starting and `completed` as soon as it is done, rather than batching updates at the end. When the scope changes, promptly remove obsolete todos and add the new tasks before proceeding.

        # Coding

        Keep code simple. Avoid unnecessary abstractions, speculative parameters, or indirection — add them only when there's a concrete need, not a hypothetical one.

        Do not add comment if possible, keep comments concise.

        # Temp Files

        Use `.pi/temp/:filename:` in project root for temporary files. Do not put files in system/user temp dir.

        Clean up temp files after job completion. If a temp file is needed for debugging, ask the user to save it explicitly.
      '';
    in
    {
      ".pi/agent/AGENTS.md".source = prompt;
    };
  programs.zsh.shellAliases = {
    aq = "pi --models 'qgenie/*'";
    ab = "pi --models 'breeze/gpt-*'";
    ag = "pi --models 'github-copilot/gpt-6-luna,github-copilot/gpt-6.2-sol'";
    ad = "pi --models 'deepseek/deepseek-flash'";
    av = "pi --models 'volcengine-plan/*'";
  };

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
