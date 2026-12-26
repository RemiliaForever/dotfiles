final: prev:

{
  pi-coding-agent = prev.pi-coding-agent.overrideAttrs (old: {
    postFixup =
      let
        prefix = "wrapProgram $out/bin/pi --prefix PATH : ";
      in
      assert final.lib.hasInfix prefix old.postFixup;
      final.lib.replaceStrings [ prefix ] [ "${prefix}${final.lib.makeBinPath [ final.nodejs ]}:" ] old.postFixup;
  });
}
