{
  lib,
  pkgs,
  ...
}: let
  # Some of these would fall back to text/plain, but xdg-open doesn't follow
  # that, and other apps claim markdown and XML.
  textTypes = [
    "application/json"
    "application/toml"
    "application/x-shellscript"
    "application/xml"
    "application/yaml"
    "text/css"
    "text/csv"
    "text/javascript"
    "text/markdown"
    "text/org"
    "text/plain"
    "text/rust"
    "text/vnd.trolltech.linguist" # what .ts files are detected as
    "text/x-c++hdr"
    "text/x-c++src"
    "text/x-chdr"
    "text/x-csrc"
    "text/x-emacs-lisp"
    "text/x-go"
    "text/x-java"
    "text/x-log"
    "text/x-lua"
    "text/x-makefile"
    "text/x-nix"
    "text/x-patch"
    "text/x-python"
    "text/x-shellscript"
    "text/x-tex"
    "text/xml"
  ];
in {
  # Replaces Helix's own desktop entry, which asks the launcher for a terminal.
  # Dolphin and GTK apps don't know about Ghostty, so they can't open it.
  environment.systemPackages = [
    (lib.hiPrio (pkgs.makeDesktopItem {
      name = "Helix";
      desktopName = "Helix";
      genericName = "Text Editor";
      comment = "Edit text files";
      icon = "helix";
      exec = "ghostty -e hx %F";
      categories = ["Utility" "TextEditor"];
      mimeTypes = textTypes;
    }))
    # Hides the entry that starts a second Emacs, which can't see the daemon's
    # buffers. "Emacs (Client)" opens a window on the daemon.
    (lib.hiPrio (pkgs.makeDesktopItem {
      name = "emacs";
      desktopName = "Emacs";
      exec = "emacs %F";
      icon = "emacs";
      noDisplay = true;
    }))
  ];

  environment.sessionVariables = {
    BROWSER = "librewolf";

    XDG_DOWNLOAD_DIR = "$HOME/Downloads";
    XDG_DOCUMENTS_DIR = "$HOME/Documents";
    XDG_PICTURES_DIR = "$HOME/Pictures";

    GSETTINGS_SCHEMA_DIR = "${pkgs.gtk3}/share/gsettings-schemas/${pkgs.gtk3.name}/glib-2.0/schemas";

    XCURSOR_THEME = "Adwaita";
    XCURSOR_SIZE = "24";
  };

  xdg = {
    portal = {
      enable = true;
      extraPortals = with pkgs; [xdg-desktop-portal-gnome xdg-desktop-portal-gtk];
      config = {
        common = {
          default = ["gtk"];
        };
      };
    };
    mime.defaultApplications =
      lib.genAttrs textTypes (_: "Helix.desktop")
      // {
        "inode/directory" = "org.kde.dolphin.desktop";
        "image/png" = "feh.desktop";
        "image/jpeg" = "feh.desktop";
        "image/webp" = "com.interversehq.qView.desktop";
        "image/gif" = "com.interversehq.qView.desktop";
        "text/html" = "librewolf.desktop";
        "video/mp4" = "mpv.desktop";
        "video/webm" = "mpv.desktop";
        "application/pdf" = "org.pwmt.zathura-pdf-mupdf.desktop";
        # zathura's comic book plugin claims these too
        "application/zip" = "org.kde.ark.desktop";
        "application/x-7z-compressed" = "org.kde.ark.desktop";
        "application/x-tar" = "org.kde.ark.desktop";
        "x-scheme-handler/http" = "librewolf.desktop";
        "x-scheme-handler/https" = "librewolf.desktop";
      };
  };
}
