{
  coreutils,
  fetchFromGitHub,
  lib,
  runtimeShell,
  rustPlatform,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "sculta";
  version = "0.4.7";

  src = fetchFromGitHub {
    owner = "wrong-nebula";
    repo = "sculta";
    tag = "v${finalAttrs.version}";
    hash = "sha256-Sv9iPdXVYE4Zd2V4Jokvp388y4xrLvawy7nSg+D/LfE=";
  };

  cargoHash = "sha256-sALel87L/uyPORFIxBDBq9iakhQ1xzxLqWj7Igp6mhw=";

  cargoBuildFlags = [ "--package=sculta-cli" ];
  cargoTestFlags = finalAttrs.cargoBuildFlags;

  preCheck = ''
    patchShebangs --build tests/fixtures/blender-python-error.sh
  '';

  postInstall = ''
    install -Dm644 SKILL.md "$out/share/sculta/SKILL.md"
    cat > "$out/bin/sculta-skill" <<EOF
    #!${runtimeShell}
    exec ${lib.getExe' coreutils "cat"} "$out/share/sculta/SKILL.md"
    EOF
    chmod +x "$out/bin/sculta-skill"
  '';

  meta = {
    description = "Headless 3D modeling CLI";
    homepage = "https://github.com/wrong-nebula/sculta";
    changelog = "https://github.com/wrong-nebula/sculta/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.gpl3Plus;
    mainProgram = "sculta";
  };
})
