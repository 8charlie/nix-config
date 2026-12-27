{pkgs, ...}: {
  # mpv plays YouTube, opened from tube (./tube.nix) or FreeTube's external
  # player button, because FreeTube's own player keeps reloading on SABR
  # requests. The nixpkgs mpv wrapper already puts yt-dlp on mpv's PATH, with a
  # JS runtime for YouTube.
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
        # Matches FreeTube's default quality. FreeTube passes the speed and
        # start time itself.
        ytdl-format = "bestvideo[height<=?1440]+bestaudio/best";
        save-position-on-quit = true;
        # ffmpeg options for googlevideo ([] keeps the commas in one value):
        # - Retry 403, because fresh URLs refuse requests for their first few
        #   seconds.
        # - Retry 400. After a mid-stream redirect, ffmpeg's redirect cache
        #   sends seeks to the redirected server. It rejects them, and the video
        #   track ends.
        # - Request 10 MB ranges over one connection, like yt-dlp. A single
        #   open-ended request is throttled to about 1 Mbps, and playback keeps
        #   stalling.
        stream-lavf-o = "reconnect_on_http_error=[400,403],request_size=10485760,multiple_requests=1";
      };

      # Matches FreeTube's default speed, for YouTube only. FreeTube's external
      # player button passes --speed, which overrides this.
      profiles.youtube = {
        profile-cond = "path:find('youtube%.com/') or path:find('youtu%.be/')";
        profile-restore = "copy";
        speed = 1.5;
      };

      scriptOpts.sponsorblock = {
        # Matches FreeTube's SponsorBlock settings. Every category is shown as a
        # chapter, but only skip_categories are skipped automatically.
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
