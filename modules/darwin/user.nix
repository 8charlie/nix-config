{pkgs, ...}: {
  system.primaryUser = "charlie";

  programs.fish.enable = true;

  # Adds the Nix fish to /etc/shells so it can be a login shell. nix-darwin adds
  # the stock macOS shells itself.
  environment.shells = [pkgs.fish];

  # macOS created the charlie account. Listing it in knownUsers lets nix-darwin
  # set its UserShell with dscl on every activation. The uid and gid must match
  # the existing account (501, staff) or activation refuses to touch it.
  users.knownUsers = ["charlie"];
  users.users.charlie = {
    home = "/Users/charlie";
    uid = 501;
    gid = 20;
    shell = pkgs.fish;
  };
}
