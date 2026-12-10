{pkgs, ...}: {
  environment.systemPackages = with pkgs; [
    _7zz
    gh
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
