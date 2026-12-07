{
  config,
  pkgs,
  ...
}: let
  sources = pkgs.callPackage ../../_sources/generated.nix {};
  s = sources.zotero;

  # Store is read-only and nvfetcher pins versions: disable the built-in updater.
  policiesJson = pkgs.writeText "zotero-policies.json" (builtins.toJSON {
    policies.DisableAppUpdate = true;
  });

  zotero = pkgs.stdenv.mkDerivation {
    pname = "zotero-bin";
    version = s.version;
    inherit (s) src;

    nativeBuildInputs = with pkgs; [
      wrapGAppsHook3
      autoPatchelfHook
      # Gecko's "relrhack" needs patchelfUnstable, see firefox-bin.
      patchelfUnstable
    ];

    buildInputs = with pkgs; [
      gtk3
      adwaita-icon-theme
      alsa-lib
      dbus-glib
      libxtst
    ];

    runtimeDependencies = with pkgs; [
      libGL
      libva.out
      pciutils
      speechd-minimal
    ];

    patchelfFlags = ["--no-clobber-old-sections"];

    installPhase = ''
      runHook preInstall

      mkdir -p $out/lib/zotero
      cp -r . $out/lib/zotero

      # Indirect entry point: upstream launcher derives CALLDIR from $0, so keep it
      # in lib/ and exec it by absolute path.
      mkdir -p $out/bin
      {
        echo "#!${pkgs.runtimeShell}"
        echo "exec $out/lib/zotero/zotero \"\$@\""
      } > $out/bin/zotero
      chmod +x $out/bin/zotero

      install -Dm644 ${policiesJson} $out/lib/zotero/distribution/policies.json

      for size in 32 64 128; do
        install -Dm644 $out/lib/zotero/icons/icon$size.png \
          $out/share/icons/hicolor/''${size}x''${size}/apps/zotero.png
      done
      install -Dm644 $out/lib/zotero/icons/symbolic.svg \
        $out/share/icons/hicolor/scalable/apps/zotero-symbolic.svg

      runHook postInstall
    '';
  };

  desktopItem = pkgs.makeDesktopItem {
    name = "zotero";
    desktopName = "Zotero";
    genericName = "Reference Management";
    comment = "Collect, organize, cite, and share your research sources";
    exec = "zotero -url %U";
    icon = "zotero";
    categories = ["Office" "Database"];
    startupNotify = true;
    mimeTypes = [
      "x-scheme-handler/zotero"
      "text/plain"
      "application/x-research-info-systems"
      "text/ris"
      "application/x-endnote-refer"
      "application/x-bibtex"
      "text/x-bibtex"
      "application/mods+xml"
      "application/rdf+xml"
      "application/vnd.citationstyles.style+xml"
      "application/marc"
    ];
  };
in {
  home.packages = [zotero desktopItem];
}
