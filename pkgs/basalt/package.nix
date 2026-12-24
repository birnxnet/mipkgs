{
  lib,
  rustPlatform,
  fetchFromGitHub,
  versionCheckHook,
  nix-update-script,
}:
# Adapted from nixpkgs (pkgs/by-name/ba/basalt), tracking upstream releases.
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "basalt";
  version = "0.14.0";

  src = fetchFromGitHub {
    owner = "erikjuhani";
    repo = "basalt";
    tag = "basalt/v${finalAttrs.version}";
    hash = "sha256-befW+AvSuKyJb53iLqhpxEEb262O8E5epObFMWnx1GE=";
  };

  cargoHash = "sha256-l+5eMw79ZX2jca3YyQjsJzA1BYNUfFALgHbgXb63Ehk=";

  # Leave out obsidian-to-zola, which builds upstream's website.
  cargoBuildFlags = ["--package=basalt-tui"];
  cargoTestFlags = ["--workspace"];

  nativeInstallCheckInputs = [versionCheckHook];
  doInstallCheck = true;

  passthru.updateScript = nix-update-script {};

  meta = {
    description = "TUI for managing Obsidian notes";
    homepage = "https://github.com/erikjuhani/basalt";
    changelog = "https://github.com/erikjuhani/basalt/blob/${finalAttrs.src.tag}/basalt/CHANGELOG.md";
    # The libraries (basalt-core, basalt-widgets) are Apache-2.0.
    license = with lib.licenses; [
      gpl3Plus
      asl20
    ];
    mainProgram = "basalt";
    platforms = lib.platforms.unix;
  };
})
