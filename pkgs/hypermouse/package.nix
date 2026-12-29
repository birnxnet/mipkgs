{
  lib,
  stdenv,
  fetchFromGitHub,
  python3,
  pkg-config,
  gobject-introspection,
  wrapGAppsHook4,
  desktop-file-utils,
  glib,
  gtk4,
  libadwaita,
  adwaita-icon-theme,
  libnotify,
  procps,
  systemd,
  xprop,
  xremap,
}: let
  pythonEnv = python3.withPackages (ps:
    with ps; [
      evdev
      pygobject3
      pyyaml
    ]);
in
  # Installing this alone is not enough: the app enables its own user units, and
  # mouse access comes from its udev rules. On NixOS it needs
  #   - the package and its units: environment.systemPackages + systemd.packages,
  #     or home.packages + systemd.user.packages in Home Manager
  #   - services.udev.packages and the `uinput` kernel module (NixOS only)
  stdenv.mkDerivation (finalAttrs: {
    pname = "hypermouse";
    version = "1.2.10";

    src = fetchFromGitHub {
      owner = "Dazfasta";
      repo = "hypermouse";
      tag = "v${finalAttrs.version}";
      hash = "sha256-yB+e79TIinIpKJj5naEeSK20I7wClPZ420VdYSJEoNw=";
    };

    nativeBuildInputs = [
      pkg-config
      gobject-introspection
      wrapGAppsHook4
      desktop-file-utils
    ];

    buildInputs = [
      glib
      gtk4
      libadwaita
    ];

    nativeCheckInputs = [pythonEnv];

    # The app writes its turbo and launcher commands into
    # ~/.config/hypermouse/xremap.yml. Use bare names there, so that the file
    # does not keep store paths that a later garbage collection removes.
    postPatch = ''
      substituteInPlace bin/hypermouse data/*.service helper/hypermouse-helper.c src/hm_tray_do.py \
        --replace-fail /usr/bin/python3 $out/libexec/hypermouse/python3
      substituteInPlace src/hm_common.py \
        --replace-fail 'sys.executable, "-I", TURBO,' '"hypermouse-turbo",' \
        --replace-fail 'shutil.which("hypermouse") or os.path.join(HERE, "hypermouse.py")' '"hypermouse"' \
        --replace-fail /usr/share/gnome-shell /run/current-system/sw/share/gnome-shell
    '';

    dontBuild = true;

    doCheck = true;
    checkPhase = ''
      runHook preCheck
      python3 tests/test_onboard.py
      runHook postCheck
    '';

    makeFlags = ["PREFIX=${placeholder "out"}"];

    postInstall = ''
      # The Makefile ignores a failed build of the tray helper.
      test -x $out/share/hypermouse/hypermouse-helper-${stdenv.hostPlatform.parsed.cpu.name}

      ln -s ${lib.getExe xremap} $out/share/hypermouse/xremap

      install -Dm644 packaging/io.github.dazfasta.Hypermouse.metainfo.xml -t $out/share/metainfo
      substituteInPlace $out/share/metainfo/*.xml --replace-fail @VERSION@ ${finalAttrs.version}

      cat > $out/bin/hypermouse-turbo <<SH
      #!${stdenv.shell}
      exec $out/libexec/hypermouse/python3 -I $out/share/hypermouse/hm-turbo.py "\$@"
      SH
      chmod +x $out/bin/hypermouse-turbo
    '';

    # Every entry point (app, both services, tray jobs) goes through this one
    # wrapped interpreter. hyprctl and ratbagctl come from the host, so that they
    # match the running compositor and ratbagd.
    dontWrapGApps = true;
    postFixup = ''
      makeWrapper ${pythonEnv}/bin/python3 $out/libexec/hypermouse/python3 \
        "''${gappsWrapperArgs[@]}" \
        --suffix XDG_DATA_DIRS : ${adwaita-icon-theme}/share \
        --prefix PATH : $out/bin \
        --suffix PATH : ${lib.makeBinPath [glib libnotify procps systemd xprop]}:/run/current-system/sw/bin
    '';

    doInstallCheck = true;
    installCheckPhase = ''
      runHook preInstallCheck
      export HOME=$(mktemp -d)
      $out/bin/hypermouse --version | grep -F ${finalAttrs.version}
      desktop-file-validate $out/share/applications/*.desktop
      if grep -rn /usr/bin/python3 $out; then exit 1; fi
      rm -rf $out/share/hypermouse/__pycache__
      runHook postInstallCheck
    '';

    meta = {
      description = "Custom mouse buttons per program: keys, macros, turbo, hypershift and scripts";
      homepage = "https://github.com/Dazfasta/hypermouse";
      changelog = "https://github.com/Dazfasta/hypermouse/blob/v${finalAttrs.version}/CHANGELOG.md";
      license = lib.licenses.gpl3Plus;
      mainProgram = "hypermouse";
      platforms = ["x86_64-linux" "aarch64-linux"];
    };
  })
