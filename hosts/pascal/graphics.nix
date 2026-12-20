{config, ...}: {
  services.xserver.videoDrivers = ["nvidia"];

  # Load before greetd, or the greeter's niri can open simpledrm's card and lose
  # it when nvidia takes over. nixpkgs only does this with services.xserver.enable.
  boot.kernelModules = ["nvidia" "nvidia_modeset" "nvidia_drm"];

  # GTX 1080
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };
  hardware.nvidia = {
    modesetting.enable = true;
    nvidiaSettings = true;
    open = false;
    package = config.boot.kernelPackages.nvidiaPackages.legacy_580;
  };
}
