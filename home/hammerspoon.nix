{
  inputs,
  lib,
  pkgs,
  ...
}: let
  # The command-line half of InstantSpaceSwitcher, which changes Space with a
  # synthetic trackpad swipe too fast to animate. It is built here because
  # upstream's app is unsigned, and the app's menu bar half would only duplicate
  # Hammerspoon's hotkeys.
  isscli = pkgs.stdenv.mkDerivation {
    pname = "isscli";
    version = inputs.instant-space-switcher.shortRev;
    src = inputs.instant-space-switcher;
    buildPhase = ''
      $CC -O2 -o ISSCli \
        Sources/ISSCli/main.c Sources/ISS/ISS.c Sources/ISS/event_serialize.c \
        -framework ApplicationServices -framework CoreFoundation -framework IOKit
    '';
    installPhase = ''
      install -Dm755 ISSCli $out/bin/ISSCli
    '';
  };

  moveWindow = pkgs.stdenv.mkDerivation {
    name = "move-window";
    dontUnpack = true;
    buildPhase = ''
      $CC -O2 -fobjc-arc ${./move-window.m} -o move-window -framework AppKit
    '';
    installPhase = ''
      install -Dm755 move-window $out/bin/move-window
    '';
  };
in
  lib.mkIf pkgs.stdenv.hostPlatform.isDarwin {
    # ~/.config/hammerspoon is a live symlink into dots/, so nothing from the
    # store can be linked inside it. init.lua loads these from ~/.local/share.
    xdg.dataFile = {
      "hammerspoon/Spoons/PaperWM.spoon".source = inputs.paperwm-spoon;
      "hammerspoon/ISSCli".source = "${isscli}/bin/ISSCli";
      "hammerspoon/move-window".source = "${moveWindow}/bin/move-window";
    };
  }
