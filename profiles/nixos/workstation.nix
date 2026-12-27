{
  imports = [
    ./base.nix
    ../../modules/common/direnv.nix
    ../../modules/common/doom-emacs.nix
    ../../modules/common/helix.nix
    ../../modules/common/latex.nix
    ../../modules/common/neovim.nix
    ../../modules/common/xdg.nix
    ../../modules/common/zed.nix
    ../../modules/nixos/home-manager.nix
    ../../modules/nixos/boot/quiet.nix
    ../../modules/nixos/desktop/audio.nix
    ../../modules/nixos/desktop/beets.nix
    ../../modules/nixos/desktop/defaults.nix
    ../../modules/nixos/desktop/dms-greeter.nix
    ../../modules/nixos/desktop/dolphin.nix
    ../../modules/nixos/desktop/filechooser.nix
    ../../modules/nixos/desktop/fonts.nix
    ../../modules/nixos/desktop/mpd.nix
    ../../modules/nixos/desktop/mpv.nix
    ../../modules/nixos/desktop/niri.nix
    ../../modules/nixos/desktop/packages.nix
    ../../modules/nixos/desktop/theming.nix
    ../../modules/nixos/desktop/tube.nix
    ../../modules/nixos/gaming.nix
    ../../modules/nixos/gc.nix
    ../../modules/nixos/man.nix
    ../../modules/nixos/nix-ld.nix
    ../../modules/nixos/security.nix
    ../../modules/nixos/xdg.nix
  ];

  services.resolved.enable = true;
}
