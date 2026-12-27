{
  config,
  lib,
  pkgs,
  ...
}: let
  dotsPath = "${config.home.homeDirectory}/.dotfiles/dots";

  # dirs for one platform only; everything else is linked on both
  linuxOnly = ["niri"];
  darwinOnly = ["hammerspoon"];
  excluded =
    if pkgs.stdenv.hostPlatform.isDarwin
    then linuxOnly
    else darwinOnly;

  # These apps also write state into their config dir, so link the dir's entries
  # one by one. ~/.config/<name> is then a real dir, and the state lands outside
  # the repo. Each app lists the state files to move out of dots/<name> when its
  # dir first stops being a single link (see below).
  linkEntries = {
    fish = ["fish_variables"];
    zed = [];
  };

  entries =
    lib.filterAttrs
    (name: _: !(builtins.elem name excluded))
    (builtins.readDir ../dots);

  linkTo = name: {source = config.lib.file.mkOutOfStoreSymlink "${dotsPath}/${name}";};

  # subdirs land in ~/.config; loose files at the top of dots/ land in ~
  dirs = lib.filterAttrs (_: type: type == "directory") entries;
  files = lib.filterAttrs (_: type: type == "regular") entries;

  linkDir = name: _:
    if linkEntries ? ${name}
    then
      lib.mapAttrs'
      (entry: _: lib.nameValuePair "${name}/${entry}" (linkTo "${name}/${entry}"))
      (builtins.readDir (../dots + "/${name}"))
    else {${name} = linkTo name;};
in {
  xdg.configFile = lib.concatMapAttrs linkDir dirs;
  home.file = lib.mapAttrs (name: _: linkTo name) files;

  # A dir newly added to linkEntries is still a single link into dots/ from the
  # previous generation. Home-manager would see the files behind it as
  # conflicts. With backupFileExtension set, it would rename them inside the
  # repo and leave links that point to themselves. So before it checks, replace
  # the old link with a real dir and move the app's state files there.
  home.activation.unlinkWholeDirs = lib.hm.dag.entryBefore ["checkLinkTargets"] (
    lib.concatStrings (lib.mapAttrsToList (name: state: ''
        dir=${lib.escapeShellArg "${config.xdg.configHome}/${name}"}
        if [[ -L "$dir" && "$(readlink "$dir")" == ${builtins.storeDir}/*-home-manager-files/* ]]; then
          run rm $VERBOSE_ARG "$dir"
          run mkdir $VERBOSE_ARG "$dir"
          ${lib.concatMapStrings (file: let
            from = lib.escapeShellArg "${dotsPath}/${name}/${file}";
          in ''
            if [[ -e ${from} ]]; then
              run mv $VERBOSE_ARG ${from} "$dir/"
            fi
          '')
          state}
        fi
      '')
      linkEntries)
  );
}
