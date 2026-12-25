{config, ...}: {
  imports = [../../modules/nixos/nvidia.nix];

  # GTX 1080
  hardware.nvidia = {
    open = false;
    package = config.boot.kernelPackages.nvidiaPackages.legacy_580;
  };
}
