final: prev:

{
  # https://github.com/YaLTeR/niri/pull/2609
  # https://github.com/YaLTeR/niri/pull/1791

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
