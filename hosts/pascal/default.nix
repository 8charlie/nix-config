{lib, ...}: {
  imports = [
    ./graphics.nix
    ./hardware.nix
    ./swap.nix
    ../../profiles/nixos/workstation.nix
  ];

  networking.hostName = "pascal";
  nixpkgs.hostPlatform = "x86_64-linux";

  # The BIOS can't turn off the UHD 630 iGPU, so block its driver to keep it out
  # of Vulkan. The TPM drivers are blocked too.
  boot = {
    blacklistedKernelModules = ["i915" "tpm_tis" "tpm_crb"];
    kernelParams = ["module_blacklist=i915"];
    initrd.systemd.emergencyAccess = false;
  };
  # skip TPM setup for a faster boot
  systemd.services.systemd-tpm2-setup.enable = false;
  systemd.services.systemd-tpm2-setup-early.enable = false;

  # The Windows reserved partition advertises the same filesystem UUID as root.
  # Use root's unique partition UUID so boot always selects the correct device.
  fileSystems."/".device = lib.mkForce "/dev/disk/by-partuuid/19f7fe31-dd12-46f5-a151-55a07237ab58";

  system.stateVersion = "25.11";
}
