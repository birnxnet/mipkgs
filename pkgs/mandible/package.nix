{
  lib,
  stdenv,
  rustPlatform,
  fetchFromGitHub,
  installShellFiles,
  gitMinimal,
  python3,
  util-linux,
  writableTmpDirAsHomeHook,
  versionCheckHook,
  nix-update-script,
}:
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "mandible";
  version = "0.9.3";

  src = fetchFromGitHub {
    owner = "AS-FOSS";
    repo = "mandible";
    tag = "v${finalAttrs.version}";
    hash = "sha256-J7Ncs29nsnIy/PWG04cp9hOaVICHFvfzUQkHppiSbjQ=";
  };

  cargoHash = "sha256-j6E5Q6Sl29C+qJ8K6z1YzJ0DdryiIHUCRruHKsJPED0=";

  nativeBuildInputs = [installShellFiles];

  postInstall =
    ''
      installManPage packaging/mandible.1
    ''
    + lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
      installShellCompletion --cmd mandible \
        --bash <($out/bin/mandible --completions bash) \
        --zsh <($out/bin/mandible --completions zsh) \
        --fish <($out/bin/mandible --completions fish)
    '';

  # Like upstream CI. Some tests change process-wide state (TMPDIR), so they
  # need nextest's one process per test.
  useNextest = true;

  # The tests probe real tools, git among them.
  nativeCheckInputs =
    [
      gitMinimal
      (python3.withPackages (ps: [ps.click]))
      writableTmpDirAsHomeHook
    ]
    ++ lib.optionals stdenv.hostPlatform.isLinux [util-linux]; # setsid

  # The TUI tests expect a color terminal and a UTF-8 locale.
  preCheck = ''
    patchShebangs mandible-extract/tests/fixtures
    export TERM=xterm-256color LANG=C.UTF-8
  '';

  cargoTestFlags = ["--no-fail-fast"];

  checkFlags = [
    # Need user namespaces or sudo, which the Nix build sandbox lacks.
    "--skip"
    "exec::containment::tests::"
    # Rename /bin/sh, which breaks with the sandbox's multicall busybox.
    "--skip"
    "exec::canary::tests::process_canary_trips_when_killed_by_something_else"
    "--skip"
    "exec::canary::tests::canary_set_reports_every_trip_a_misbehaving_probe_causes"
  ];

  nativeInstallCheckInputs = [versionCheckHook];
  doInstallCheck = true;

  passthru.updateScript = nix-update-script {};

  meta = {
    description = "Universal, interactive TUI reference for command-line tools";
    homepage = "https://github.com/AS-FOSS/mandible";
    changelog = "https://github.com/AS-FOSS/mandible/releases/tag/${finalAttrs.src.tag}";
    license = with lib.licenses; [
      mit
      asl20
    ];
    mainProgram = "mandible";
    platforms = lib.platforms.unix;
  };
})
