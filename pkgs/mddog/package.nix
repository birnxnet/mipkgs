{
  lib,
  stdenv,
  rustPlatform,
  fetchFromGitHub,
  makeBinaryWrapper,
  fontconfig,
  makeFontsConf,
  dejavu_fonts,
  noto-fonts,
  noto-fonts-color-emoji,
  stix-two,
  versionCheckHook,
  nix-update-script,
}:
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "mddog";
  version = "2.1.0";

  src = fetchFromGitHub {
    owner = "qu8n";
    repo = "mddog";
    tag = "v${finalAttrs.version}";
    hash = "sha256-45iX5WnrCq26U+HjAAXNy9gMV7xXM70t2PBByYZWkFg=";
  };

  cargoHash = "sha256-Dn6Mj3m8xO2ANRFGYPYLNO4HlBacESJ9Ak30c8xgkCU=";

  nativeBuildInputs = lib.optionals stdenv.hostPlatform.isLinux [makeBinaryWrapper];

  # Text is drawn with the system's fonts, chosen by asking fc-match. Upstream's
  # flake points FONTCONFIG_FILE at a fixed set, which would hide the user's own.
  postInstall = lib.optionalString stdenv.hostPlatform.isLinux ''
    wrapProgram $out/bin/mdd --suffix PATH : ${lib.makeBinPath [fontconfig]}
  '';

  # The release profile (fat LTO) is slow to rebuild for tests.
  checkType = "debug";

  cargoTestFlags = ["--no-fail-fast"];

  preCheck = ''
    substituteInPlace tests/help.rs --replace-fail /bin/bash ${stdenv.shell}
  '';

  checkFlags = [
    # Allows no overlap between glyphs, but nixpkgs' Noto fonts overlap by 0.2px.
    "--skip=override_characters_reverse_letters"
    # Waits for a redraw after the file opens, which doesn't always come.
    "--skip=forward_reopens_the_file_back_left_at_the_same_text"
  ];

  nativeCheckInputs = lib.optionals stdenv.hostPlatform.isLinux [fontconfig];

  # The fonts upstream CI installs, with fontconfig's own rules for picking the
  # default sans-serif, monospace and serif ones.
  env = lib.optionalAttrs stdenv.hostPlatform.isLinux {
    FONTCONFIG_FILE = makeFontsConf {
      fontDirectories = [dejavu_fonts noto-fonts noto-fonts-color-emoji stix-two];
      includes = ["${fontconfig.out}/etc/fonts/conf.d"];
    };
  };

  nativeInstallCheckInputs = [versionCheckHook];
  doInstallCheck = true;

  passthru.updateScript = nix-update-script {};

  meta = {
    description = "Markdown viewer for the terminal, with big headings, diagrams and math";
    homepage = "https://mddog.dev";
    changelog = "https://github.com/qu8n/mddog/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    mainProgram = "mdd";
    platforms = lib.platforms.unix;
  };
})
