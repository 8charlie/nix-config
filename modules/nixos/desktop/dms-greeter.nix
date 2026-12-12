{
  imports = [./dms.nix ./niri.nix];

  services = {
    displayManager.ly.enable = false;
    displayManager.dux-greeter = {
      enable = true;
      compositor = {
        name = "niri";
      };
      # use charlie's Dux Shell theme on the greeter
      configHome = "/home/charlie";
      logs = {
        save = true;
        path = "/tmp/dms-greeter.log";
      };
    };
  };
}
