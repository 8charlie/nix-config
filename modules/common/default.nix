{
  # Only the modules every host needs. Profiles and hosts import the rest.
  imports = [
    ./features.nix
    ./gc.nix
    ./time.nix
  ];
}
