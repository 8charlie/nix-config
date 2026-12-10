{
  imports = [./dms.nix ./niri.nix];

  services = {
    displayManager.ly.enable = false;
    displayManager.dms-greeter = {
      enable = true;
      compositor = {
        name = "niri";
      };
      # use charlie's DankMaterialShell theme on the greeter
      configHome = "/home/charlie";
      configFiles = [
        "/home/charlie/.config/dms/settings.json"
      ];
      logs = {
        save = true;
        path = "/tmp/dms-greeter.log";
      };
    };
  };
}
