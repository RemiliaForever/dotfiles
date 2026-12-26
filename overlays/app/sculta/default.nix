{
  coreutils,
  fetchFromGitHub,
  lib,
  runtimeShell,
  rustPlatform,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "sculta";
  version = "0.5.1";

  src = fetchFromGitHub {
    owner = "wrong-nebula";
    repo = "sculta";
    tag = "v${finalAttrs.version}";
    hash = "sha256-P4XQwGS0kDlgL5H8tXVtuujAmIh2NhLF1EZp50cVJQ4=";
  };

  cargoHash = "sha256-O7/qGGY0U8nZj/z6yR7PayQwucXiD+OPs9SMbIildMk=";

  cargoBuildFlags = [ "--package=sculta-cli" ];
  cargoTestFlags = finalAttrs.cargoBuildFlags;
  checkFlags = [
    "--skip"
    "ledger_cli_splits_real_mcp_journal_into_five_buckets"
  ];

  preCheck = ''
    patchShebangs --build tests/fixtures/blender-python-error.sh
  '';

  postInstall = ''
    install -Dm644 skills/sculta/SKILL.md "$out/share/sculta/SKILL.md"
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
