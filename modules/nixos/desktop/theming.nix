# Apps that follow Dux Shell's wallpaper colors. The shell regenerates its
# color files (via matugen) on every wallpaper change; these hook apps up to
# them.
{pkgs, ...}: let
  kde = pkgs.kdePackages;
  # KDE apps (Dolphin, the file dialog) read their colors from the groups in
  # kdeglobals, which only plasma-apply-colorscheme fills in; it also tells
  # running KDE apps to repaint. It skips a scheme that is already current,
  # and the shell rewrites the same scheme name each time, so the name is
  # cleared first.
  applyKdeColors = pkgs.writeShellScript "apply-kde-colors" ''
    ${kde.kconfig}/bin/kwriteconfig6 --file kdeglobals --group General --key ColorScheme --delete
    exec ${kde.plasma-workspace}/bin/plasma-apply-colorscheme DankMatugen
  '';
in {
  systemd.user.services.dms-kde-colors = {
    description = "Apply Dux Shell's colors to KDE apps";
    wantedBy = ["graphical-session.target"];
    after = ["graphical-session.target"];
    unitConfig.ConditionPathExists = "%h/.local/share/color-schemes/DankMatugen.colors";
    environment.QT_QPA_PLATFORM = "offscreen";
    serviceConfig = {
      Type = "oneshot";
      ExecStart = applyKdeColors;
    };
  };
  systemd.user.paths.dms-kde-colors = {
    wantedBy = ["graphical-session.target"];
    pathConfig.PathChanged = "%h/.local/share/color-schemes/DankMatugen.colors";
  };

  # Discord (Vencord): enable the theme the shell writes. Checked on each
  # switch, since a running Discord can write its own copy of the settings
  # back over this file.
  home-manager.users.charlie = {lib, ...}: {
    home.activation.vencordTheme = lib.hm.dag.entryAfter ["writeBoundary"] ''
      f="$HOME/.config/Vencord/settings/settings.json"
      jq=${pkgs.jq}/bin/jq
      if [ -f "$f" ] && ! $jq -e '.enabledThemes // [] | index("dank-discord.css")' "$f" > /dev/null; then
        tmp=$(mktemp)
        $jq '.enabledThemes = (.enabledThemes // []) + ["dank-discord.css"]' "$f" > "$tmp"
        run mv "$tmp" "$f"
      fi
    '';
  };
}
