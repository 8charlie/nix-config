{config, ...}: {
  imports = [../../modules/nixos/nvidia.nix];

  hardware.nvidia = {
    open = true;
    package = config.boot.kernelPackages.nvidiaPackages.stable;
  };
}
