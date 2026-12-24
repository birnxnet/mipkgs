{
  lib,
  stdenv,
  buildGoModule,
  go,
  fetchFromGitHub,
  installShellFiles,
  versionCheckHook,
  nix-update-script,
}:
# Adapted from nixpkgs (pkgs/by-name/do/doggo), tracking upstream releases.
buildGoModule (finalAttrs: {
  pname = "doggo";
  version = "1.5.0";

  src = fetchFromGitHub {
    owner = "mr-karan";
    repo = "doggo";
    tag = "v${finalAttrs.version}";
    hash = "sha256-Q506BB6kaT8YvXtetYLr0msPx47sgD1GZ2WkLf33Koo=";
  };

  # Upstream asks for the newest Go patch release, often before nixpkgs has it.
  postPatch = ''
    sed -i 's/^go 1\..*/go ${go.version}/' go.mod
  '';

  vendorHash = "sha256-L1TNirp8cecWk8xpqG2n05/a9QHcdE0XqbuVn/VeLts=";

  subPackages = ["cmd/doggo"];

  env.CGO_ENABLED = 0;

  ldflags = [
    "-s"
    "-w"
    "-X main.buildVersion=v${finalAttrs.version}"
  ];

  nativeBuildInputs = [installShellFiles];

  # Test the whole module, not just the command. The web server isn't
  # installed, and embeds a documentation site that needs yarn to build.
  excludedPackages = ["web"];
  preCheck = ''
    unset subPackages
  '';

  checkFlags = [
    # Query real nameservers, which the Nix build sandbox can't reach.
    "-skip=^TestLoadAuthoritativeNameserver"
  ];

  postInstall = lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
    installShellCompletion --cmd doggo \
      --bash <($out/bin/doggo completions bash) \
      --zsh <($out/bin/doggo completions zsh) \
      --fish <($out/bin/doggo completions fish)
  '';

  nativeInstallCheckInputs = [versionCheckHook];
  doInstallCheck = true;

  passthru.updateScript = nix-update-script {};

  meta = {
    description = "Command-line DNS client for humans, with DoH, DoT, DoQ and DNSCrypt support";
    homepage = "https://doggo.mrkaran.dev/";
    changelog = "https://github.com/mr-karan/doggo/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.gpl3Only;
    mainProgram = "doggo";
    platforms = lib.platforms.unix;
  };
})
