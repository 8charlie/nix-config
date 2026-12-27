{
  lib,
  pkgs,
  ...
}: let
  bundleId = "local.helix-finder";

  # .ts is left out because macOS treats it as MPEG video, and .html because it
  # belongs to the browser.
  extensions = [
    "c"
    "conf"
    "cpp"
    "css"
    "csv"
    "diff"
    "el"
    "go"
    "h"
    "ini"
    "java"
    "js"
    "json"
    "kdl"
    "log"
    "lua"
    "md"
    "nix"
    "org"
    "patch"
    "py"
    "rs"
    "sh"
    "tex"
    "toml"
    "txt"
    "xml"
    "yaml"
    "yml"
  ];

  infoPlist = pkgs.writeText "Info.plist" (lib.generators.toPlist {escape = true;} {
    CFBundleIdentifier = bundleId;
    CFBundleName = "Helix";
    CFBundleExecutable = "Helix";
    CFBundlePackageType = "APPL";
    CFBundleVersion = "1";
    CFBundleShortVersionString = "1.0";
    LSUIElement = true; # no Dock icon
    CFBundleDocumentTypes = [
      {
        CFBundleTypeName = "Text";
        CFBundleTypeRole = "Editor";
        # the strongest claim, so macOS may pick Helix without being told to
        LSHandlerRank = "Owner";
        CFBundleTypeExtensions = extensions;
      }
    ];
  });

  # Finder hands files to an app as an event, which a terminal program can't
  # receive. This app passes them on to Helix.
  helixApp = pkgs.stdenv.mkDerivation {
    name = "helix-finder";
    dontUnpack = true;
    buildPhase = ''
      $CC -O2 -fobjc-arc -DFISH='"${lib.getExe pkgs.fish}"' \
        ${./helix-finder.m} -o Helix -framework AppKit
    '';
    installPhase = ''
      app=$out/Applications/Helix.app/Contents
      install -Dm755 Helix $app/MacOS/Helix
      install -Dm644 ${infoPlist} $app/Info.plist
    '';
  };

  # Not run on activation, because macOS 26.4 and later ask for confirmation of
  # each change.
  setDefaults = pkgs.writeShellApplication {
    name = "helix-finder-defaults";
    runtimeInputs = [pkgs.duti];
    text = ''
      # macOS only accepts apps it has registered
      /System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister \
        -f "/Applications/Nix Apps/Helix.app"

      for ext in ${lib.concatStringsSep " " extensions}; do
        current=$(duti -x "$ext" 2>/dev/null | tail -n 1 || true)
        if [ "$current" = ${bundleId} ]; then
          continue
        fi
        echo "setting .$ext"
        duti -s ${bundleId} ".$ext" all || echo "could not set .$ext" >&2
      done
    '';
  };
in {
  environment.systemPackages = [helixApp setDefaults];
}
