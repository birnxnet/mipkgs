{
  lib,
  rustPlatform,
  fetchFromGitHub,
  makeBinaryWrapper,
  openssh,
  rsync,
  versionCheckHook,
  nix-update-script,
}:
# Adapted from nixpkgs (pkgs/by-name/la/lazyrsync), tracking upstream releases.
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "lazyrsync";
  version = "0.4.0";

  src = fetchFromGitHub {
    owner = "westpoint-io";
    repo = "lazyrsync";
    tag = "v${finalAttrs.version}";
    hash = "sha256-v4/UvglfXHmTmotK3wb0czKHyTJbWiDb6uxMuBmkwIo=";
  };

  cargoHash = "sha256-FP5zPyt961m5xCuWdXoYLYcj8vP01X6IgFlDqnhHpOk=";

  nativeBuildInputs = [makeBinaryWrapper];

  nativeCheckInputs = [rsync];

  postInstall = ''
    wrapProgram $out/bin/lazyrsync \
      --suffix PATH : ${lib.makeBinPath [rsync openssh]}
  '';

  nativeInstallCheckInputs = [versionCheckHook];
  doInstallCheck = true;

  passthru.updateScript = nix-update-script {};

  meta = {
    description = "Terminal UI for rsync with profiles, dry-run preview and live progress";
    homepage = "https://lazyrsync.westpoint.io/";
    changelog = "https://github.com/westpoint-io/lazyrsync/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    license = lib.licenses.mit;
    mainProgram = "lazyrsync";
    platforms = lib.platforms.unix;
  };
})
