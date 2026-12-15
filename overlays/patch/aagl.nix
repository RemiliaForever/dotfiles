final: prev:

let
  override = {
    extraPkgs = pkgs: [ pkgs.bubblewrap ];
  };

in
{
  honkers-launcher = prev.honkers-launcher.override override;
  anime-game-launcher = prev.anime-game-launcher.override override;
  honkers-railway-launcher = prev.honkers-railway-launcher.override override;
  sleepy-launcher = prev.sleepy-launcher.override override;

  anime-games-launcher = prev.anime-games-launcher.override (override // {
    unwrapped = prev.anime-games-launcher.unwrapped.overrideAttrs (_: {
      version = "2.3.1";
      src = prev.fetchFromGitHub {
        owner = "an-anime-team";
        repo = "anime-games-launcher";
        rev = "v2.3.1";
        hash = "sha256-XudgtzgEEkqhmg4t1BUaz61V5nltkcPVSEXVoTXGp9Y=";
        fetchSubmodules = true;
      };
      cargoHash = "sha256-UNaiuTpiwBtBa8/qI14aahyXHO3PTmvVSDVjgtBjVfk=";
    });
  });
}
