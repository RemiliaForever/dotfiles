{
  # nix-build -E 'with import <nixpkgs> {}; callPackage ./example-package.nix {}'

  nixpkgs.overlays = [
    (final: prev: {
      agent-of-empires = final.callPackage ./app/agent-of-empires { };
      berkeley-mono = final.callPackage ./app/berkeley-mono { };
      kotlin-lsp = final.callPackage ./app/kotlin-lsp { }; # https://github.com/NixOS/nixpkgs/pull/482845
      rtun = final.callPackage ./app/rtun { };
      qqmusic = final.callPackage ./app/qqmusic { official = prev.qqmusic; };
      sculta = final.callPackage ./app/sculta { };
    })
    (import ./patch/update.nix)
    (import ./patch/pr.nix)
    (import ./patch/aagl.nix)
    (import ./patch/pi-coding-agent.nix)
  ];

  # nixpkgs.config.permittedInsecurePackages = [
  #   "pnpm-10.34.0"
  # ];
}
