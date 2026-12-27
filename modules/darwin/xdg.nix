{
  config,
  lib,
  ...
}: {
  # Mirrors the NixOS option so common modules can set it on both platforms.
  # Drop it if nix-darwin gains its own.
  options.environment.sessionVariables = lib.mkOption {
    type = lib.types.attrsOf lib.types.str;
    default = {};
    description = "Variables set in shells and, through launchd, in GUI apps.";
  };

  config = {
    environment.variables = config.environment.sessionVariables;

    # GUI apps don't inherit shell variables, only launchd's.
    launchd.user.agents.session-variables = {
      # double quotes, so the agent's shell expands $HOME
      script = lib.concatStrings (lib.mapAttrsToList (name: value: ''
          /bin/launchctl setenv ${name} "${value}"
        '')
        config.environment.sessionVariables);
      serviceConfig.RunAtLoad = true;
    };

    # HISTFILE can't be a session variable. It would stay exported when zsh
    # assigns its own, and a bash started from zsh would write to zsh's history.
    programs.bash.interactiveShellInit = ''
      HISTFILE="$HOME/.local/state/bash/history"
    '';

    home-manager.users.charlie = {
      config,
      lib,
      ...
    }: {
      # WGETRC pointing at a missing file is a fatal error.
      xdg.configFile."wget/wgetrc".text = ''
        hsts-file = ${config.xdg.stateHome}/wget/hsts
      '';

      # Some tools write the file but not its parent directory.
      home.activation.xdgParentDirs = lib.hm.dag.entryAfter ["writeBoundary"] ''
        run mkdir -p \
          "$HOME"/.config/{git,npm} \
          "$HOME"/.local/state/{bash,node,python,wget}
      '';
    };
  };
}
