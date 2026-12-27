{pkgs, ...}: {
  environment.systemPackages = [pkgs.rmpc];

  # a user service, because a system one can't reach the session's PipeWire
  home-manager.users.charlie = {config, ...}: {
    services = {
      mpd = {
        enable = true;
        musicDirectory = "${config.home.homeDirectory}/Music";
        extraConfig = ''
          # rescan when files are added (e.g. nicotine downloads)
          auto_update "yes"

          audio_output {
            type "pipewire"
            name "PipeWire"
          }
        '';
      };
      mpd-mpris = {
        enable = true;
      };
    };
  };
}
