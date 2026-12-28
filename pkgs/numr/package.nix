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
  version = "0.12.0";

  src = fetchFromGitHub {
    owner = "nasedkinpv";
    repo = "numr";
    tag = "v${finalAttrs.version}";
    hash = "sha256-ywlzERBIzEMmgyFPxikkFa2KlY057ghw+fIg859mSYU=";
  };

  cargoHash = "sha256-6rbGJeXCGrl+CQgHxZha2899ZNt6QGAh+HrA7nL24bI=";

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
