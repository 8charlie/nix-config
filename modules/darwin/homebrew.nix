{
  config,
  inputs,
  ...
}: {
  imports = [inputs.nix-homebrew.darwinModules.nix-homebrew];

  nix-homebrew = {
    enable = true;
    user = config.system.primaryUser;
    enableRosetta = false;
    taps = {
      "homebrew/homebrew-core" = inputs.homebrew-core;
      "homebrew/homebrew-cask" = inputs.homebrew-cask;
    };
    mutableTaps = false;
  };

  homebrew = {
    enable = true;
    # match nix-homebrew so cleanup doesn't try to untap nix-managed taps
    taps = builtins.attrNames config.nix-homebrew.taps;
    # removes any formula/cask not listed here, so this list is the whole truth
    # ("zap" would also delete their app data)
    onActivation.cleanup = "uninstall";
    brews = [
    ];
    casks = [
      "antigravity-cli"
      "battery"
      "discord"
      "firefox"
      "hammerspoon"
      "karabiner-elements"
      "librewolf"
      "spotify"
      "zotero"
    ];
  };
}
