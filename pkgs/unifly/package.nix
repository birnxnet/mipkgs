{
  lib,
  stdenv,
  rustPlatform,
  fetchFromGitHub,
  llvmPackages,
  installShellFiles,
  cacert,
  versionCheckHook,
  nix-update-script,
}:
# Adapted from nixpkgs (pkgs/by-name/un/unifly), tracking upstream releases.
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "unifly";
  version = "0.18.0";

  src = fetchFromGitHub {
    owner = "hyperb1iss";
    repo = "unifly";
    tag = "v${finalAttrs.version}";
    hash = "sha256-HcROQ+a8IJzHPsyx5gXxf/HPhdnZYm9bOc54x19YWs0=";
  };

  cargoHash = "sha256-4LeJkpU3TzZw1NY24yzWmwwqwkYY1A/BmhGAOiz5/48=";

  nativeBuildInputs = [
    llvmPackages.bintools # .cargo/config.toml links with lld
    installShellFiles
  ];

  # The HTTP client refuses to start without CA certificates, even offline.
  nativeCheckInputs = [cacert];

  # The release profile (LTO) is slow to rebuild for tests.
  checkType = "debug";

  cargoTestFlags = ["--no-fail-fast"];

  postInstall =
    ''
      installManPage $(find target -path '*/release/build/unifly-*/out/man/*.1')
    ''
    + lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
      installShellCompletion --cmd unifly \
        --bash <($out/bin/unifly completions bash) \
        --zsh <($out/bin/unifly completions zsh) \
        --fish <($out/bin/unifly completions fish)
    '';

  nativeInstallCheckInputs = [versionCheckHook];
  doInstallCheck = true;

  passthru.updateScript = nix-update-script {};

  meta = {
    description = "CLI and TUI for managing UniFi networks";
    homepage = "https://hyperb1iss.github.io/unifly/";
    changelog = "https://github.com/hyperb1iss/unifly/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.asl20;
    mainProgram = "unifly";
    platforms = lib.platforms.unix;
  };
})
