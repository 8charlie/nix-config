{pkgs, ...}: {
  environment.systemPackages = with pkgs; [
    _7zz
    ghostty-bin
    gnumake
    mpv
    tmux
    vesktop
    vscode
    uv
    yazi
  ];
}
