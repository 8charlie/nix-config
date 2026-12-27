{
  # Point tools that write straight into $HOME at the XDG base dirs instead.
  # Some don't create the parent directory, so each platform's own xdg.nix does.
  environment.sessionVariables = {
    # These are the spec's defaults, but some apps only follow XDG when the
    # variables are set.
    XDG_CONFIG_HOME = "$HOME/.config";
    XDG_DATA_HOME = "$HOME/.local/share";
    XDG_CACHE_HOME = "$HOME/.cache";
    XDG_STATE_HOME = "$HOME/.local/state";

    # config
    CLAUDE_CONFIG_DIR = "$HOME/.config/claude";
    GIT_CONFIG_GLOBAL = "$HOME/.config/git/config";
    IPYTHONDIR = "$HOME/.config/ipython";
    NPM_CONFIG_USERCONFIG = "$HOME/.config/npm/npmrc";
    WGETRC = "$HOME/.config/wget/wgetrc";

    # Makes Jupyter use platformdirs, which on Linux moves its config to
    # ~/.config/jupyter. Its data stays in ~/.local/share/jupyter. This also
    # silences the "migrate to jupyter_platform_dirs" deprecation warning.
    JUPYTER_PLATFORM_DIRS = "1";

    # data
    CARGO_HOME = "$HOME/.local/share/cargo";

    # cache
    NPM_CONFIG_CACHE = "$HOME/.cache/npm";

    # state and history
    PYTHON_HISTORY = "$HOME/.local/state/python/history"; # python >= 3.13
    NODE_REPL_HISTORY = "$HOME/.local/state/node/history";
  };
}
