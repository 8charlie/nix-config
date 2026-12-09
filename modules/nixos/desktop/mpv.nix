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
        # ffmpeg options for googlevideo (the [] keep the comma inside one
        # value; mpv splits this option at commas):
        # - reconnect_on_http_error 403: fresh URLs answer 403 for the first
        #   ~4s and mpv gives up on the first one; retry (0s, 1s, 3s, ...)
        # - reconnect_on_http_error 400: googlevideo often 302s a stream to
        #   another server mid-playback. On a seek ffmpeg (8.1) goes back to
        #   the original URL but, when the current range is (nearly) all
        #   read, sends it down the open connection to the *redirected*
        #   server, which answers 400. Without a retry the seek fails and
        #   the video track ends for good while audio plays on (hit clicking
        #   to ~58:00 on dyeea15BcH8). The retry opens a fresh connection,
        #   which works.
        # - request_size + multiple_requests: fetch in 10 MB ranges over one
        #   connection, like yt-dlp. A single open-ended request (ffmpeg's
        #   default) is throttled to ~1 Mbps, barely above playback speed,
        #   so mpv buffered only a few seconds ahead and kept stalling;
        #   ranges come at full speed (176 vs 1.1 Mbps when measured).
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
