# One nixpkgs-unstable instance, as the `unstable` module argument, for every
# module that takes packages from it; each of those imports this file. It is
# imported with this system's nixpkgs config, which legacyPackages would
# ignore (e.g. allowUnfree).
{
  config,
  inputs,
  pkgs,
  ...
}: {
  _module.args.unstable = import inputs.nixpkgs-unstable {
    inherit (pkgs.stdenv.hostPlatform) system;
    inherit (config.nixpkgs) config;
  };
}
