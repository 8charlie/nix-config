# Dolphin as the file manager: folders opened through xdg-open, and "Show in
# folder" (org.freedesktop.FileManager1) from Firefox and other apps.
{pkgs, ...}: let
  kde = pkgs.kdePackages;
  plugins = p: "${p}/${kde.qtbase.qtPluginPrefix}";
  service = "share/dbus-1/services/org.kde.dolphin.FileManager1.service";
  # KDE's own Qt theme, for the same reason as the portal in
  # ./filechooser.nix, plus video thumbnails. A wrapper rather than an
  # override, so Dolphin still comes from the binary cache.
  #
  # The D-Bus service is rewritten to start this wrapper, and without its
  # SystemdService= line: that unit isn't linked by NixOS (it ships under
  # share/systemd/user), and a NixOS-defined unit would get a minimal PATH
  # that Dolphin then can't launch itself or other apps from. Without the
  # line dbus-broker starts it with the session's environment, as it does
  # Nautilus.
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
