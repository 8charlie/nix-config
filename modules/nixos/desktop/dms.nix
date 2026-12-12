{
  # formerly DankMaterialShell; the command is still `dms`
  programs.dux-shell = {
    enable = true;
    # niri and Hyprland start it themselves
    systemd.enable = false;
  };

  # for the shell's power profile switcher
  services.power-profiles-daemon.enable = true;
}
