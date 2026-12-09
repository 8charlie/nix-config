{
  imports = [./wayland.nix];

  programs.niri.enable = true;

  xdg.portal.config.niri = {
    default = ["gnome" "gtk"];
    "org.freedesktop.impl.portal.ScreenCast" = ["gnome"];
    "org.freedesktop.impl.portal.Screenshot" = ["gnome"];
    # FileChooser is set in ./filechooser.nix (yazi). Not the gnome portal's:
    # that one is Nautilus, which glitches outside a GNOME session (save
    # dialogs stuck in an empty location, e.g. Zotero's export)
  };
}
