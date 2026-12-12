{pkgs, ...}: {
  # YouTube is watched in mpv (via tube, see ./tube.nix, or FreeTube's
  # external player button) since FreeTube's own player keeps reloading on
  # SABR requests.
  # mpv's nixpkgs wrapper already puts yt-dlp (with a JS runtime for
  # YouTube) on its PATH.
  home-manager.users.charlie = {
    home.packages = [pkgs.yt-dlp];

    programs.mpv = {
      enable = true;
      scripts = with pkgs.mpvScripts; [
        sponsorblock
        uosc
        mpris
      ];

      config = {
        # uosc replaces the built-in OSC and OSD bar
        osc = "no";
        osd-bar = "no";
        # matches FreeTube's default quality; speed and start time are passed
        # by FreeTube itself
        ytdl-format = "bestvideo[height<=?1440]+bestaudio/best";
        save-position-on-quit = true;
        # ffmpeg options for googlevideo ([] keeps the commas in one value):
        # - retry 403: fresh URLs refuse requests for their first few seconds
        # - retry 400: after a mid-stream redirect, ffmpeg's redirect cache
        #   sends seeks to the redirected server, which rejects them and the
        #   video track ends
        # - 10 MB ranges over one connection, like yt-dlp: a single open-ended
        #   request is throttled to ~1 Mbps and playback keeps stalling
        stream-lavf-o = "reconnect_on_http_error=[400,403],request_size=10485760,multiple_requests=1";
      };

      # FreeTube's default speed, for YouTube only (FreeTube's external player
      # button passes --speed itself, which still wins)
      profiles.youtube = {
        profile-cond = "path:find('youtube%.com/') or path:find('youtu%.be/')";
        profile-restore = "copy";
        speed = 1.5;
      };

      scriptOpts.sponsorblock = {
        # mirrors the SponsorBlock settings in FreeTube: everything is shown
        # as a chapter, only sponsor/selfpromo/interaction are auto-skipped
        categories = "sponsor,selfpromo,interaction,intro,outro,preview,filler,music_offtopic";
        skip_categories = "sponsor,selfpromo,interaction";
        make_chapters = "yes";
        report_views = "no";
      };

      bindings = {
        "c" = "script-binding uosc/chapters";
        "MBTN_RIGHT" = "script-binding uosc/menu";
      };
    };
  };
}
