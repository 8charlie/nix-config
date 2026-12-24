{pkgs, ...}: {
  # language servers and formatters come from neovim.nix
  environment.systemPackages = [pkgs.zed-editor];
}
