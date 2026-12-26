final: prev:

{
  # https://github.com/YaLTeR/niri/pull/2609
  # https://github.com/YaLTeR/niri/pull/1791

  # https://github.com/NixOS/nixpkgs/pull/607276
  deluge-gtk = prev.deluge-gtk.overrideAttrs (_: { pname = "deluge"; });
  deluge = final.deluge-gtk;
  deluged = prev.deluged.overrideAttrs (_: { pname = "deluge"; });

  # https://github.com/NixOS/nixpkgs/pull/607145
  qq = prev.qq.overrideAttrs (old: {
    buildInputs = (old.buildInputs or [ ]) ++ final.lib.optionals final.stdenv.hostPlatform.isLinux [ final.nettle_3 ];
  });

  # https://github.com/Alexays/Waybar/pull/5510
  waybar = prev.waybar.overrideAttrs (oldAttrs: {
    patches = (oldAttrs.patches or [ ]) ++ [
      (final.fetchpatch {
        url = "https://github.com/Alexays/Waybar/commit/989552951f3cbf662436f22b2fcc3092535e0470.patch";
        hash = "sha256-3XkhH8kpgejhGY1ESIW4BCXirvOqfYvuhIrkPX+79Bg=";
      })
    ];
  });
}
