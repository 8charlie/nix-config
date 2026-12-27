{
  # only the NixOS schedule; modules/common/gc.nix sets how long to keep things
  nix.gc = {
    dates = "weekly";
    randomizedDelaySec = "45min";
  };

  nix.optimise.dates = ["weekly"];
}
