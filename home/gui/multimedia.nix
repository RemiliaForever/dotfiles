{
  pkgs,
  cudaSupport ? false,
  rocmSupport ? false,
  ...
}:

let
  mpkgs =
    if cudaSupport then
      pkgs.pkgsCuda
    else if rocmSupport then
      pkgs.pkgsRocm
    else
      pkgs;
in
{
  home.packages = with pkgs; [
    ardour
    bambu-studio
    darktable
    kdePackages.kdenlive
    kdePackages.kwave
    krita

    mpkgs.blender
    mpkgs.obs-studio
  ];
}
