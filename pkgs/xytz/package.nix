{
  lib,
  stdenv,
  buildGoModule,
  fetchFromGitHub,
  makeBinaryWrapper,
  ffmpeg,
  mpv,
  yt-dlp,
  versionCheckHook,
  nix-update-script,
}:
buildGoModule (finalAttrs: {
  pname = "xytz";
  version = "0.9.4";

  src = fetchFromGitHub {
    owner = "xdagiz";
    repo = "xytz";
    tag = "v${finalAttrs.version}";
    hash = "sha256-sIANRdQRzyEFXi4TLTHcxOQNHeEMR5xoXYhPTB3sy9U=";
  };

  vendorHash = "sha256-4JEbi+5OO5UPRWrGgKavwGWF48/kPUEUQDd2t2f/24w=";

  env.CGO_ENABLED = 0;

  ldflags = [
    "-s"
    "-w"
    "-X github.com/xdagiz/xytz/internal/version.Version=${finalAttrs.version}"
  ];

  nativeBuildInputs = [makeBinaryWrapper];

  # The tests expect a build without a version, and write scripts that start
  # with /usr/bin/env, which the sandbox lacks.
  preCheck = ''
    unset ldflags
    substituteInPlace internal/downloader/download_integration_test.go \
      --replace-fail "/usr/bin/env bash" ${stdenv.shell}
  '';

  # Last on PATH, so that a newer yt-dlp installed by the user wins.
  postInstall = ''
    wrapProgram $out/bin/xytz \
      --suffix PATH : ${lib.makeBinPath [yt-dlp ffmpeg mpv]}
  '';

  nativeInstallCheckInputs = [versionCheckHook];
  doInstallCheck = true;

  passthru.updateScript = nix-update-script {};

  meta = {
    description = "TUI for searching, downloading and playing YouTube videos";
    homepage = "https://github.com/xdagiz/xytz";
    changelog = "https://github.com/xdagiz/xytz/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    mainProgram = "xytz";
    platforms = lib.platforms.unix;
  };
})
