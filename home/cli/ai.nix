{ pkgs, ... }:

{
  home.packages = with pkgs; [
    pi-coding-agent
    agent-of-empires
    sculta
  ];

  home.file =
    let
      prompt = pkgs.writeText "prompt" ''
        # Response

        Write in English by default. Always reply to the user in Chinese. Keep proper nouns in their original form.

        Format replies to the user as markdown.

        # Workflow

        OS is NixOS. If a command is not available, invoke it via `nix shell nixpkgs#<package> -c <command>`.
        Before reporting a task complete, clean up incidental artifacts you generated (e.g. `nix build`'s `result` symlink, scratch files under `/tmp`). Leave alone pre-existing files, normal build outputs (`target/`, `dist/`), and outputs the user asked to keep. Ask if unsure.

        Create manual git worktrees under `.pi/worktrees/` at the project root. Agent of Empires (AoE) owns `.pi/aoe-worktrees/<branch>`; if the current directory is inside it, you are on that session's branch in a separate checkout — work in place, avoid nested worktrees or branch switches, and do not push unless asked (AoE may clean up the worktree and branch later).

        Do not recursively search the entire home directory or broad configuration roots such as `~/.config`. Restrict searches to relevant projects, application directories, or files.

        Use `bg_run` instead of `bash` for long-running shell tasks, such as builds, test suites, dev servers, and large file transfers. Set `isAgent: false` and default to `surviveReload: true` to preserve ordinary shell tasks across an in-process Pi `/reload`. Do not use `nohup` or `setsid` to detach tasks, as this prevents tracking.

        Use `pi-subagents` for all delegated agent work. Always run subagents in the background (async); do not block or wait synchronously. Do not launch agents through `bg_run` with `isAgent: true`.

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

  home.sessionVariables.PI_BG_FEATURES = "process";

  programs.zsh.shellAliases = {
    aq = "pi --models 'qgenie/*'";
    ab = "pi --models 'breeze/gpt-*'";
    ag = "pi --models 'github-copilot/gpt-6-luna,github-copilot/gpt-6.2-sol'";
    ad = "pi --models 'deepseek/deepseek-flash'";
    av = "pi --models 'volcengine-plan/*'";
  };
}
