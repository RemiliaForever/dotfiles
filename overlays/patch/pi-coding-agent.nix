final: prev:

{
  pi-coding-agent = final.symlinkJoin {
    inherit (prev.pi-coding-agent) pname version meta;
    paths = [ prev.pi-coding-agent ];
    nativeBuildInputs = [ final.makeWrapper ];
    postBuild = ''
      rm "$out/bin/pi"
      makeWrapper ${final.lib.getExe prev.pi-coding-agent} "$out/bin/pi" \
        --prefix PATH : ${final.lib.makeBinPath [ final.nodejs ]}
    '';
  };
}
