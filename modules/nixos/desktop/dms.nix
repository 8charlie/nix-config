{
  # formerly DankMaterialShell; the command is still `dms`
  programs.dux-shell = {
    enable = true;
    # niri starts it itself
    systemd.enable = false;
  };

  # for the shell's power profile switcher
  services.power-profiles-daemon.enable = true;
}
