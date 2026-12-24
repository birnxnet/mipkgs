{
  lib,
  buildGoModule,
  fetchFromGitHub,
  versionCheckHook,
  nix-update-script,
}:
# Not the JavaScript type checker that nixpkgs calls `flow`.
buildGoModule (finalAttrs: {
  pname = "flow";
  version = "1.2.0";

  src = fetchFromGitHub {
    owner = "programmersd21";
    repo = "flow";
    tag = "v${finalAttrs.version}";
    hash = "sha256-n1tm99YNPt8QCGrnS8v0xvzeQxrq/lzSqp91/DySmhY=";
  };

  vendorHash = "sha256-jkLNNASxhZ92B/4fd1VmMvmaM3lSgTdNdGiMjdeOKXQ=";

  subPackages = ["cmd/flow"];

  env.CGO_ENABLED = 0;

  ldflags = [
    "-s"
    "-w"
    "-X main.version=${finalAttrs.version}"
  ];

  # Test the whole module, except what needs a real network interface.
  preCheck = ''
    unset subPackages
    export FLOW_SKIP_NETWORK_TESTS=1
  '';

  nativeInstallCheckInputs = [versionCheckHook];
  doInstallCheck = true;

  passthru.updateScript = nix-update-script {};

  meta = {
    description = "Real-time network bandwidth monitor for the terminal";
    homepage = "https://github.com/programmersd21/flow";
    changelog = "https://github.com/programmersd21/flow/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    license = lib.licenses.mit;
    mainProgram = "flow";
    platforms = lib.platforms.unix;
  };
})
