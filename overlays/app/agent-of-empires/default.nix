{
  fcitx5,
  lib,
  makeWrapper,
  nodejs,
  stdenv,
  symlinkJoin,
}:

let
  # nixd 2.9.4 incorrectly flags builtins.getFlake as unknown.
  getFlake = builtins.getAttr "getFlake" builtins;
  upstream = getFlake "github:agent-of-empires/agent-of-empires/6fce36e323ce7890da57082922bb94c4a9af023e";
  aoe = upstream.packages.${stdenv.hostPlatform.system}.aoe-with-web.overrideAttrs (old: {
    patches = (old.patches or [ ]) ++ [ ./reset-fcitx-on-live-shortcuts.patch ];
  });
  runtimePath = lib.makeBinPath [
    fcitx5
    nodejs
    # pi-acp # for structured view
  ];
in
symlinkJoin {
  inherit (aoe) pname version meta;
  paths = [ aoe ];
  nativeBuildInputs = [ makeWrapper ];
  postBuild = ''
    rm "$out/bin/aoe"
    makeWrapper ${lib.getExe aoe} "$out/bin/aoe" \
      --prefix PATH : ${runtimePath}
  '';
}
