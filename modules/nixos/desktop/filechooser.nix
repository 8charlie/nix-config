# File dialogs that go through xdg-desktop-portal (Firefox's save and upload
# dialogs, Chromium/Electron apps, GTK4 apps) open yazi in a ghostty window
# instead of the GTK chooser.
#
# Saving: yazi starts on a placeholder file with the suggested name; Enter on
# it saves there. To save elsewhere, rename/move the placeholder (or create a
# new file with `a`) and press Enter on that. Quitting yazi cancels, and the
# placeholder is deleted.
{
  config,
  lib,
  pkgs,
  ...
}: let
  chooser."org.freedesktop.impl.portal.FileChooser" = ["termfilechooser"];
in {
  xdg.portal = {
    extraPortals = [pkgs.xdg-desktop-portal-termfilechooser];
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

  # In ~/.config: the portal's only other config path is compiled in as
  # $out/etc/xdg in the store, so /etc/xdg is never read.
  # single-instance off so ghostty stays in the foreground until yazi exits,
  # rather than handing the window to a running instance and returning at once
  # (which the portal would read as a cancel). The class is the window's app
  # id, which dots/niri/config.kdl floats and focuses.
  home-manager.users.charlie.xdg.configFile."xdg-desktop-portal-termfilechooser/config".text = ''
    [filechooser]
    cmd=yazi-wrapper.sh
    default_dir=$HOME/Downloads
    env=TERMCMD=ghostty --gtk-single-instance=false --class=com.mitchellh.ghostty.filechooser -e
    open_mode=suggested
    save_mode=suggested
  '';
}
