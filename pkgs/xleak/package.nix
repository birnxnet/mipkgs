{
  lib,
  rustPlatform,
  fetchFromGitHub,
  versionCheckHook,
  nix-update-script,
}:
# Adapted from nixpkgs (pkgs/by-name/xl/xleak), tracking upstream releases.
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "xleak";
  version = "0.2.6";

  src = fetchFromGitHub {
    owner = "bgreenwell";
    repo = "xleak";
    tag = "v${finalAttrs.version}";
    hash = "sha256-+w03XXQVsoMjsrdmw/+2umB3/aq/Nhisxcdi01v1xDY=";
  };

  cargoHash = "sha256-ct03BgNozJUERq9pqOw/igVk8wWmqSV4JQ2ysNyH7mk=";

  nativeInstallCheckInputs = [versionCheckHook];
  doInstallCheck = true;

  passthru.updateScript = nix-update-script {};

  meta = {
    description = "Terminal Excel viewer with an interactive TUI";
    homepage = "https://github.com/bgreenwell/xleak";
    changelog = "https://github.com/bgreenwell/xleak/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    license = lib.licenses.mit;
    mainProgram = "xleak";
    platforms = lib.platforms.unix;
  };
})
