{
  inputs,
  lib,
  pkgs,
  ...
}: {
  # adds pkgs.claude-desktop, built against this system's nixpkgs
  nixpkgs.overlays = [inputs.claude-desktop.overlays.default];

  # The zotero package runs on the Firefox ESR that Zotero pins, packaged as
  # firefox-esr-<N>-bin-unwrapped. Zotero often keeps an ESR past its end of
  # life, when nixpkgs marks it insecure. Accept any version, as Zotero's own
  # download does. Setting this makes nixpkgs ignore permittedInsecurePackages.
  nixpkgs.config.allowInsecurePredicate = pkg:
    builtins.match "firefox-esr-[0-9]+-bin-unwrapped" (lib.getName pkg) != null;

  environment.systemPackages = with pkgs; [
    adwaita-icon-theme
    alsa-utils
    antigravity-cli
    appimage-run
    baobab
    bat
    bluetui
    bluez
    bluez-tools
    (bottles.override {removeWarningPopup = true;})
    cargo
    chromium
    # claude-desktop-fhs would run the app under bwrap. Every Claude Code
    # session it starts would then lack sudo, /etc/ssh and /etc/gitconfig. Only
    # Cowork's VM needs the FHS variant.
    claude-desktop
    clang-tools
    (discord.override {
      withOpenASAR = true;
      withVencord = true;
    })
    dnsutils
    efibootmgr
    fd
    feh
    ffmpeg
    freetube
    fuse
    fzf
    gcc
    gh
    ghostty
    git
    gnome-system-monitor
    gnumake
    gparted
    gtk3
    gtk4
    htop
    kdePackages.ark
    lutris
    man-pages
    nicotine-plus
    nix-search-cli
    nodejs
    (p7zip.override {enableUnfree = true;})
    proton-vpn
    python3
    qbittorrent
    ripgrep
    rofi
    rustc
    spotify
    tmux
    unzip
    uv
    vim
    # The FHS sandbox only passes in listed parts of /etc, and /etc/ssl/cert.pem
    # (see ../nix-ld.nix) isn't one. Drop the override once nixpkgs's
    # buildFHSEnv lists it.
    ((vscode.fhsWithPackages (ps: with ps; [zlib openssl.dev pkg-config])).overrideAttrs (old: {
      extraBwrapArgs = old.extraBwrapArgs ++ ["--symlink /.host-etc/ssl/cert.pem /etc/ssl/cert.pem"];
    }))
    wget
    yazi
    zathura
    zotero
    # Opens Zotero's PDFs in the Emacs daemon (pdf-tools) instead of Zotero's
    # reader. To use it, set Zotero > Settings > General > "Open PDFs using" to
    # /run/current-system/sw/bin/zotero-emacs. Zotero passes it only the file
    # path. Opening at a page, from an annotation, still uses the system viewer,
    # because Zotero can only pass a page to Evince and Okular.
    (writeShellApplication {
      name = "zotero-emacs";
      runtimeInputs = [jq];
      text = ''
        emacsclient --no-wait --reuse-frame --alternate-editor= "$@"
        # Emacs can't take focus when another app started the request, so on
        # niri focus the Emacs frame used last: the one --reuse-frame opened
        # the file in.
        if [ -n "''${NIRI_SOCKET-}" ]; then
          id=$(niri msg --json windows | jq -r '
            [.[] | select(.app_id == "emacs")]
            | max_by([.focus_timestamp.secs, .focus_timestamp.nanos])
            | .id // empty')
          if [ -n "$id" ]; then
            niri msg action focus-window --id "$id"
          fi
        fi
      '';
    })
  ];
}
