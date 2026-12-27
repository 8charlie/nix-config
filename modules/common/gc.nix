{
  # Shared by NixOS and nix-darwin, which schedule with different options. NixOS
  # has `dates`, set in modules/nixos/gc.nix. nix-darwin has `interval`, which
  # already defaults to weekly.
  nix.gc = {
    automatic = true;
    options = "--delete-older-than 7d";
  };

  nix.optimise.automatic = true;
}
