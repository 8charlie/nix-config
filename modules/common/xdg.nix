{
  # Stop assorted tools from dumping dotfiles/dot-dirs straight into $HOME by
  # pointing them at the XDG base dirs. Some won't create the parent directory
  # themselves, so each platform's own xdg.nix does.
  environment.sessionVariables = {
    # Set these explicitly as some applications only follow XDG when the
    # variables are present, even though these are the specification defaults.
    XDG_CONFIG_HOME = "$HOME/.config";
    XDG_DATA_HOME = "$HOME/.local/share";
    XDG_CACHE_HOME = "$HOME/.cache";
    XDG_STATE_HOME = "$HOME/.local/state";

    # ---- config -> ~/.config ----
    CLAUDE_CONFIG_DIR = "$HOME/.config/claude";
    GIT_CONFIG_GLOBAL = "$HOME/.config/git/config";
    IPYTHONDIR = "$HOME/.config/ipython";
    NPM_CONFIG_USERCONFIG = "$HOME/.config/npm/npmrc";
    WGETRC = "$HOME/.config/wget/wgetrc";

    # opts jupyter into platformdirs. On Linux: config -> ~/.config/jupyter,
    # data -> ~/.local/share/jupyter (unchanged), runtime -> XDG. Also silences
    # the "migrate to jupyter_platform_dirs" deprecation warning.
    JUPYTER_PLATFORM_DIRS = "1";

    # ---- data -> ~/.local/share ----
    CARGO_HOME = "$HOME/.local/share/cargo";

    # ---- cache -> ~/.cache ----
    NPM_CONFIG_CACHE = "$HOME/.cache/npm";

    # ---- state / history -> ~/.local/state ----
    PYTHON_HISTORY = "$HOME/.local/state/python/history"; # python >= 3.13
    NODE_REPL_HISTORY = "$HOME/.local/state/node/history";
  };
}
