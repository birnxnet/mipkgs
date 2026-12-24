{
  lib,
  rustPlatform,
  fetchFromGitHub,
  makeBinaryWrapper,
  curl,
  versionCheckHook,
  nix-update-script,
}:
# Adapted from nixpkgs (pkgs/by-name/us/usbtree), tracking upstream releases.
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "usbtree";
  version = "0.1.4";

  src = fetchFromGitHub {
    owner = "gnomeria";
    repo = "usbtree";
    tag = "v${finalAttrs.version}";
    hash = "sha256-nplwuiMSX1UuUXlZGbhT4JL0uzGyzGXuRYyzbfKBOi8=";
  };

  cargoHash = "sha256-b3ycFrakCQlcCvJ7I5vZ7d2pZV4dBJR0oY0bGSayCYY=";

  nativeBuildInputs = [makeBinaryWrapper];

  # curl downloads newer USB ID lists. udisksctl (safe eject) comes from the
  # host, since it has to match the running daemon.
  postInstall = ''
    wrapProgram $out/bin/usbtree --suffix PATH : ${lib.makeBinPath [curl]}
  '';

  nativeInstallCheckInputs = [versionCheckHook];
  doInstallCheck = true;

  passthru.updateScript = nix-update-script {};

  meta = {
    description = "Live USB device tree for the terminal, with activity metrics on Linux";
    homepage = "https://gnomeria.github.io/usbtree/";
    changelog = "https://github.com/gnomeria/usbtree/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    license = lib.licenses.mit;
    mainProgram = "usbtree";
    platforms = with lib.platforms; linux ++ darwin;
  };
})
