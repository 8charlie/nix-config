{pkgs, ...}: {
  # language servers and formatters come from neovim.nix
  environment.systemPackages = [pkgs.helix];

  environment.variables = {
    EDITOR = "hx";
    VISUAL = "hx";
  };
}
