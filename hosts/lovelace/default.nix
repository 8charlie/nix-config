{
  imports = [
    ./graphics.nix
    ./hardware.nix
    ../../profiles/nixos/workstation.nix
  ];

  networking.hostName = "lovelace";
  nixpkgs.hostPlatform = "x86_64-linux";

  systemd.services.NetworkManager-wait-online.enable = false;

  system.stateVersion = "25.11";
}
