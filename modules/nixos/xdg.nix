{
  # Additions to ../common/xdg.nix that macOS lacks or, for HISTFILE, sets
  # differently.
  environment.sessionVariables = {
    # ---- config -> ~/.config ----
    GTK2_RC_FILES = "$HOME/.config/gtk-2.0/gtkrc";

    # ---- cache -> ~/.cache ----
    CUDA_CACHE_PATH = "$HOME/.cache/nvidia/ComputeCache";
    ICEAUTHORITY = "$HOME/.cache/ICEauthority";
    XCOMPOSECACHE = "$HOME/.cache/X11/xcompose";

    # ---- state / history -> ~/.local/state ----
    HISTFILE = "$HOME/.local/state/bash/history";
  };

  # Some tools write the file but not its parent directory. Wget also needs a
  # real config file: WGETRC pointing at a missing file is a fatal error.
  systemd.user.tmpfiles.users.charlie.rules = [
    "d %h/.config/git 0755 - - -"
    "d %h/.config/gtk-2.0 0755 - - -"
    "d %h/.config/npm 0755 - - -"
    "d %h/.config/vim 0755 - - -"
    "d %h/.config/wget 0755 - - -"
    "f %h/.config/wget/wgetrc 0644 - - - hsts-file\\x20=\\x20%h/.local/state/wget/hsts"
    "d %h/.cache/X11/xcompose 0755 - - -"
    "d %h/.cache/nvidia/ComputeCache 0755 - - -"
    "d %h/.local/state/bash 0755 - - -"
    "d %h/.local/state/python 0755 - - -"
    "d %h/.local/state/node 0755 - - -"
    "d %h/.local/state/vim 0755 - - -"
    "d %h/.local/state/wget 0755 - - -"
  ];
}
