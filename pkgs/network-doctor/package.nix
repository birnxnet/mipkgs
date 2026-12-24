{
  lib,
  stdenv,
  buildGoModule,
  fetchFromGitHub,
  installShellFiles,
  makeBinaryWrapper,
  bashInteractive,
  iproute2,
  nftables,
  util-linux,
  versionCheckHook,
  nix-update-script,
}:
buildGoModule (finalAttrs: {
  pname = "network-doctor";
  version = "2.6.0";

  src = fetchFromGitHub {
    owner = "heymaikol";
    repo = "network-doctor";
    tag = "v${finalAttrs.version}";
    hash = "sha256-tP9iE9uVrFEylUWtaZR8gF69K9iR7c5+JgJxMTjUvwI=";
  };

  vendorHash = "sha256-Jra+kojvtEed592EcGVZa2rcQO0/NvaTty3IM5CLp9o=";

  # The simulator only works on Linux; upstream doesn't ship it elsewhere.
  subPackages =
    ["cmd/netdoc"]
    ++ lib.optionals stdenv.hostPlatform.isLinux ["cmd/netdoc-sim"];

  env.CGO_ENABLED = 0;

  ldflags = [
    "-s"
    "-w"
    "-X main.version=${finalAttrs.version}"
  ];

  nativeBuildInputs =
    [installShellFiles]
    ++ lib.optionals stdenv.hostPlatform.isLinux [makeBinaryWrapper];

  # The completion tests need compgen, which the build shell's bash lacks.
  nativeCheckInputs = [bashInteractive];

  # Test the whole module, not just the two commands. contrib isn't installed,
  # and its tests fail on btrfs (they expect directories to have two links).
  excludedPackages = ["contrib"];
  preCheck = ''
    unset subPackages
  '';

  checkFlags = [
    # Runs /bin/sleep, which the Nix build sandbox lacks.
    "-skip=^TestAdvertisedNamesBoundsInheritedStdout$"
  ];

  postInstall =
    ''
      installManPage packaging/netdoc.1
      installShellCompletion packaging/completions/netdoc.{bash,fish}
      installShellCompletion --zsh --name _netdoc packaging/completions/netdoc.zsh
    ''
    + lib.optionalString stdenv.hostPlatform.isLinux ''
      installManPage packaging/netdoc-sim.1
      installShellCompletion packaging/completions/netdoc-sim.{bash,fish}
      installShellCompletion --zsh --name _netdoc-sim packaging/completions/netdoc-sim.zsh

      wrapProgram $out/bin/netdoc-sim \
        --suffix PATH : ${lib.makeBinPath [iproute2 nftables util-linux]}
    '';

  nativeInstallCheckInputs = [versionCheckHook];
  doInstallCheck = true;

  passthru.updateScript = nix-update-script {};

  meta = {
    description = "TUI that diagnoses network connectivity and names the layer where the connection breaks";
    homepage = "https://networkdoctor.dev/";
    changelog = "https://github.com/heymaikol/network-doctor/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.asl20;
    mainProgram = "netdoc";
    platforms = lib.platforms.unix;
  };
})
