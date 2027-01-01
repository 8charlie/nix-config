{
  inputs,
  lib,
  pkgs,
  ...
}: let
  paperwm = pkgs.applyPatches {
    name = "PaperWM.spoon";
    src = inputs.paperwm-spoon;
    patches = [./paperwm-position.patch];
  };

  # Resolve Lua symbols in Hammerspoon's LuaSkin. Keep the standalone tools
  # for Hammerspoon versions that can't load the module.
  spaces = pkgs.stdenv.mkDerivation {
    pname = "hammerspoon-spaces";
    version = inputs.instant-space-switcher.shortRev;
    src = inputs.instant-space-switcher;
    buildPhase = ''
      cp ${./space-move.h} space-move.h
      $CC -O2 -c Sources/ISS/ISS.c Sources/ISS/event_serialize.c
      iss=(ISS.o event_serialize.o -framework ApplicationServices -framework CoreFoundation -framework IOKit)
      $CC -O2 -fobjc-arc -I. -ISources/ISS -I${pkgs.lua5_4}/include \
        -bundle -undefined dynamic_lookup -o spaces.so ${./spaces.m} -framework AppKit "''${iss[@]}"
      $CC -O2 -o ISSCli Sources/ISSCli/main.c "''${iss[@]}"
      $CC -O2 -fobjc-arc -I. ${./move-window.m} -o move-window -framework AppKit
    '';
    installPhase = ''
      install -Dm755 spaces.so $out/lib/spaces.so
      install -Dm755 -t $out/bin ISSCli move-window
    '';
  };
in
  lib.mkIf pkgs.stdenv.hostPlatform.isDarwin {
    # ~/.config/hammerspoon is a live symlink into dots/, so nothing from the
    # store can be linked inside it. init.lua loads these from ~/.local/share.
    xdg.dataFile = {
      "hammerspoon/Spoons/PaperWM.spoon".source = paperwm;
      "hammerspoon/spaces.so".source = "${spaces}/lib/spaces.so";
      "hammerspoon/ISSCli".source = "${spaces}/bin/ISSCli";
      "hammerspoon/move-window".source = "${spaces}/bin/move-window";
    };
  }
