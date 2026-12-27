# Use KDE's file dialog for apps that open theirs through xdg-desktop-portal,
# such as Firefox, Chromium, Electron and GTK4 apps. Only FileChooser comes from
# the KDE portal. Everything else keeps its backend.
{
  config,
  lib,
  pkgs,
  ...
}: let
  chooser."org.freedesktop.impl.portal.FileChooser" = ["kde"];
  portal = pkgs.kdePackages.xdg-desktop-portal-kde;
in {
  xdg.portal = {
    extraPortals = [portal];
    config = {
      common = chooser;
      niri = lib.mkIf config.programs.niri.enable chooser;
    };
  };

  # dbus-broker starts the portal through this unit, but the package installs
  # it under share/systemd/user, which NixOS doesn't link. Once it ships in
  # lib/systemd/user, everything here except the environment can go.
  systemd.user.services.plasma-xdg-desktop-portal-kde = {
    description = "Xdg Desktop Portal For KDE";
    partOf = ["graphical-session.target"];
    serviceConfig = {
      Type = "dbus";
      BusName = "org.freedesktop.impl.portal.desktop.kde";
      ExecStart = "${portal}/libexec/xdg-desktop-portal-kde";
      Slice = "session.slice";
    };
    # Use KDE's own Qt theme. The session-wide gtk3 one gives the dialog
    # Adwaita's icons, which lack KDE's icon names and are invisible on dark
    # backgrounds.
    environment = {
      QT_QPA_PLATFORMTHEME = "kde";
      QT_PLUGIN_PATH = "${pkgs.kdePackages.plasma-integration}/${pkgs.kdePackages.qtbase.qtPluginPrefix}";
    };
  };
}
