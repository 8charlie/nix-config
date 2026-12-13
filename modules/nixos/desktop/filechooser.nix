# File dialogs that go through xdg-desktop-portal (Firefox's save and upload
# dialogs, Chromium/Electron apps, GTK4 apps) use KDE's file dialog. Only
# FileChooser comes from the KDE portal; everything else keeps its backend.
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
      # defining this replaces the hyprland-portals.conf Hyprland ships, so
      # restate its default as well
      hyprland =
        lib.mkIf config.programs.hyprland.enable
        ({default = ["hyprland" "gtk"];} // chooser);
    };
  };

  # dbus-broker starts the portal through this unit, but the package installs
  # it under share/systemd/user, which NixOS doesn't link; the fields below
  # can go once it ships in lib/systemd/user (keep the environment).
  systemd.user.services.plasma-xdg-desktop-portal-kde = {
    description = "Xdg Desktop Portal For KDE";
    partOf = ["graphical-session.target"];
    serviceConfig = {
      Type = "dbus";
      BusName = "org.freedesktop.impl.portal.desktop.kde";
      ExecStart = "${portal}/libexec/xdg-desktop-portal-kde";
      Slice = "session.slice";
    };
    # KDE's own Qt theme. The session-wide gtk3 one gives the dialog
    # Adwaita's icons, which lack KDE's icon names and vanish on dark
    # backgrounds.
    environment = {
      QT_QPA_PLATFORMTHEME = "kde";
      QT_PLUGIN_PATH = "${pkgs.kdePackages.plasma-integration}/${pkgs.kdePackages.qtbase.qtPluginPrefix}";
    };
  };
}
