{
  config,
  inputs,
  lib,
  pkgs,
  unstable,
  ...
}: {
  imports = [../../common/unstable.nix];

  # Adds pkgs.claude-desktop, built against this system's nixpkgs.
  nixpkgs.overlays = [inputs.claude-desktop.overlays.default];

  # unstable.zotero (below) runs on the Firefox ESR that Zotero itself pins
  # (app/config.sh, GECKO_VERSION_LINUX), packaged as
  # firefox-esr-<N>-bin-unwrapped; nothing else in nixpkgs has that name.
  # Zotero tends to stay on an ESR after Mozilla ends it (140 went EOL on
  # 2026-10-13 while Zotero 10 still shipped it), and nixpkgs then marks the
  # runtime insecure. Accept Zotero's choice of runtime at any version, as its
  # official download does, so this never needs updating.
  #
  # Setting allowInsecurePredicate makes nixpkgs ignore
  # permittedInsecurePackages, so keep honouring that list here too.
  nixpkgs.config.allowInsecurePredicate = pkg:
    builtins.match "firefox-esr-[0-9]+-bin-unwrapped" (lib.getName pkg)
    != null
    || builtins.elem
    (pkg.name or "${pkg.pname or ""}-${pkg.version or ""}")
    (config.nixpkgs.config.permittedInsecurePackages or []);

  environment.systemPackages = with pkgs; [
    adwaita-icon-theme
    alsa-utils
    unstable.antigravity-cli
    appimage-run
    baobab
    bat
    bluetui
    bluez
    bluez-tools
    (bottles.override {
      removeWarningPopup = true;
      # bottles thinks it is offline, so first-run setup can't download a
      # runner: usebottles.com's Cloudflare rejects pycurl's default
      # User-Agent (403, error 1010) and ping.usebottles.com is down (522).
      # Send the curl UA bottles already fakes elsewhere and probe the
      # component repo instead. Drop once upstream is fixed.
      bottles-unwrapped = bottles-unwrapped.overrideAttrs (old: {
        postPatch =
          (old.postPatch or "")
          + ''
            substituteInPlace \
              bottles/backend/utils/connection.py \
              bottles/backend/managers/repository.py \
              bottles/backend/managers/installer.py \
              bottles/backend/repos/repo.py \
              --replace-fail 'c = pycurl.Curl()' 'c = pycurl.Curl(); c.setopt(pycurl.USERAGENT, "curl/7.79.1")'
            substituteInPlace bottles/backend/utils/connection.py \
              --replace-fail "https://ping.usebottles.com" "https://proxy.usebottles.com/repo/components/index.yml"
          '';
      });
    })
    cargo
    chromium
    # Not claude-desktop-fhs: that runs the app under bwrap, and every Claude
    # Code session it spawns inherits it (no sudo, no /etc/ssh or
    # /etc/gitconfig). The FHS variant is only needed for Cowork's VM.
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
    flameshot
    # YouTube keeps changing its SABR streaming protocol, and FreeTube ships
    # hotfixes for it often (0.25.2, 0.25.3 and 0.26.0 were all SABR fixes).
    # nixos-26.05 lags behind and leaves the player stuck reloading on
    # "SABR request" errors, so take FreeTube from nixos-unstable instead.
    unstable.freetube
    fuse
    fzf
    gcc
    ghostty
    git
    gnome-system-monitor
    gnumake
    gparted
    gtk3
    gtk4
    htop
    librewolf
    lutris
    man-pages
    nautilus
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
    sioyek
    spotify
    tmux
    unzip
    uv
    vim
    (vscode.fhsWithPackages (ps: with ps; [zlib openssl.dev pkg-config]))
    wget
    yazi
    zathura
    # From unstable, which runs Zotero on the exact Firefox ESR Zotero pins
    # (see allowInsecurePredicate above). Stable channels have instead built
    # it against nixpkgs' own firefox-esr, which drifts ahead of what Zotero
    # supports: on nixos-26.05 that killed Zotero 9 after most Connector saves
    # ("IPDL error: Illegal load attempt of blob: URL from web" while indexing
    # the HTML snapshot; nixpkgs#561292).
    unstable.zotero
    # Opens Zotero's PDFs in the Emacs daemon (pdf-tools) instead of Zotero's
    # reader. Zotero > Settings > General > "Open PDFs using" > Choose... >
    # /run/current-system/sw/bin/zotero-emacs. Zotero passes it only the file
    # path; opening at a page (from an annotation) still goes to the system
    # viewer, as Zotero only knows how to pass a page to Evince and Okular.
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
