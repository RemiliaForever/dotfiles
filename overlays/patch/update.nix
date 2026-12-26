final: prev:

{
  # Static GnuTLS development output retains a leancrypto reference.
  # gnutls =
  #   if prev.stdenv.hostPlatform.isStatic then
  #     prev.gnutls.overrideAttrs (_: { disallowedReferences = [ ]; })
  #   else
  #     prev.gnutls;

  vue-language-server =
    (prev.vue-language-server.override {
      pnpm_11_27_0 = final.pnpm_11;
    }).overrideAttrs
      (old: {
        # pnpm 11.29 requires workspace packages to remain present during prune.
        preInstall =
          builtins.replaceStrings
            [ "mv packages packages.dontpruneme" "mv packages.dontpruneme packages" ]
            [ "cp -r packages packages.dontpruneme" "rm -rf packages; mv packages.dontpruneme packages" ]
            old.preInstall;
      });
}
