# Dolphin is the file manager. It opens folders for xdg-open and for "Show in
# folder" (org.freedesktop.FileManager1) in Firefox and other apps.
{pkgs, ...}: let
  kde = pkgs.kdePackages;
  plugins = p: "${p}/${kde.qtbase.qtPluginPrefix}";
  service = "share/dbus-1/services/org.kde.dolphin.FileManager1.service";
  # Adds video thumbnails and KDE's own Qt theme, which it needs for the same
  # reason as the portal in ./filechooser.nix. This is a wrapper rather than an
  # override, so Dolphin still comes from the binary cache.
  #
  # The D-Bus service is rewritten to start this wrapper and to drop its
  # SystemdService= line. NixOS doesn't link the unit that line names, because
  # it ships under share/systemd/user. Defining the unit in NixOS would give
  # Dolphin a minimal PATH, from which it can't launch itself or other apps.
  # Without the line, dbus-broker starts Dolphin with the session's environment.
  dolphin = pkgs.symlinkJoin {
    name = "dolphin-${kde.dolphin.version}";
    paths = [kde.dolphin];
    nativeBuildInputs = [pkgs.makeWrapper];
    postBuild = ''
      wrapProgram $out/bin/dolphin \
        --set QT_QPA_PLATFORMTHEME kde \
        --prefix QT_PLUGIN_PATH : ${plugins kde.plasma-integration}:${plugins kde.ffmpegthumbs}
      rm $out/${service}
      sed -e "s|^Exec=.*|Exec=$out/bin/dolphin --daemon|" -e '/^SystemdService=/d' \
        ${kde.dolphin}/${service} > $out/${service}
    '';
  };
in {
  environment.systemPackages = [dolphin];

  # preview and details in a popup when hovering a file
  home-manager.users.charlie.qt.kde.settings.dolphinrc.General.ShowToolTips = true;
}
