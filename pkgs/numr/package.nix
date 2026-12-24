{
  lib,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  aws-lc,
  cacert,
  versionCheckHook,
  nix-update-script,
}:
# Adapted from nixpkgs (pkgs/by-name/nu/numr), tracking upstream releases.
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "numr";
  version = "0.11.2";

  src = fetchFromGitHub {
    owner = "nasedkinpv";
    repo = "numr";
    tag = "v${finalAttrs.version}";
    hash = "sha256-ZLlXWSdhtVvOzBLMG0lI+miMGMfin4BQIlo0ngwe2x4=";
  };

  cargoHash = "sha256-jRrGJSpSV87eXrAGXDmeA2+PCbUOCWWMeZ7NvV2IAc0=";

  nativeBuildInputs = [pkg-config];

  # nixpkgs makes aws-lc-sys link the system library.
  buildInputs = [aws-lc];

  # The HTTP client refuses to start without CA certificates, even offline.
  nativeCheckInputs = [cacert];

  # Like upstream CI. The release profile (LTO, panic=abort) is slow to rebuild for tests.
  checkType = "debug";

  # Sets the setgid bit, which the Nix build sandbox forbids.
  checkFlags = ["--skip=persistence::tests::private_overwrite_preserves_file_and_existing_directory_modes"];

  nativeInstallCheckInputs = [versionCheckHook];
  doInstallCheck = true;

  passthru.updateScript = nix-update-script {};

  meta = {
    description = "Text calculator for natural language expressions with a vim-style TUI";
    homepage = "https://github.com/nasedkinpv/numr";
    changelog = "https://github.com/nasedkinpv/numr/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    mainProgram = "numr";
    platforms = lib.platforms.unix;
  };
})
