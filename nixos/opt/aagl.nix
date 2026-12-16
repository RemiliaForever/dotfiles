{ aagl, ... }:

{
  imports = [ aagl.nixosModules.default ];

  aagl.enableNixpkgsReleaseBranchCheck = false;

  nix.settings = aagl.nixConfig;

  # aaglx
  programs = {
    honkers-launcher.enable = true;
    # anime-game-launcher.enable = true;
    # honkers-railway-launcher.enable = true;
    # sleepy-launcher.enable = true;

    anime-games-launcher.enable = true;
  };
}
