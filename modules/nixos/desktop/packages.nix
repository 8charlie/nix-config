{
  inputs,
  pkgs,
  unstable,
  ...
}: {
  imports = [../../common/unstable.nix];

  # Adds pkgs.claude-desktop, built against this system's nixpkgs.
  nixpkgs.overlays = [inputs.claude-desktop.overlays.default];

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
    zotero
  ];
}
