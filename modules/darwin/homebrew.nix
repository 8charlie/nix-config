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
    # match nix-homebrew, so cleanup doesn't try to untap the taps it manages
    taps = builtins.attrNames config.nix-homebrew.taps;
    # Uninstalls any formula or cask not listed here. "zap" would also delete
    # their app data.
    onActivation.cleanup = "uninstall";
    onActivation.upgrade = true;
    brews = [
    ];
    casks = [
      "antigravity-cli"
      "chatgpt"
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
