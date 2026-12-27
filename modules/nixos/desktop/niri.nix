{
  imports = [./wayland.nix];

  programs.niri.enable = true;

  xdg.portal.config.niri = {
    default = ["gnome" "gtk"];
    "org.freedesktop.impl.portal.ScreenCast" = ["gnome"];
    "org.freedesktop.impl.portal.Screenshot" = ["gnome"];
    # ./filechooser.nix sets FileChooser to KDE's. The gnome portal uses
    # Nautilus, whose save dialogs get stuck in an empty location outside a
    # GNOME session (e.g. Zotero's export).
  };
}
