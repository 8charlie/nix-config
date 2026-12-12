{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";
    dms = {
      url = "github:AvengeMedia/DankMaterialShell/stable";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-darwin = {
      url = "github:nix-darwin/nix-darwin/nix-darwin-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-homebrew.url = "github:zhaofengli/nix-homebrew";
    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    tube = {
      url = "github:8charlie/tube";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # Unofficial Nix packaging of Anthropic's Claude Desktop Linux .deb; it
    # auto-bumps to each new official release. `nix flake update
    # claude-desktop` to pick one up (the app does not self-update on Linux).
    claude-desktop = {
      url = "github:aaddrick/claude-desktop-debian";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    paperwm-spoon = {
      url = "github:mogenson/PaperWM.spoon";
      flake = false;
    };
    instant-space-switcher = {
      url = "github:jurplel/InstantSpaceSwitcher";
      flake = false;
    };
  };

  outputs = inputs @ {
    nixpkgs,
    nix-darwin,
    ...
  }: let
    mkNixos = host:
      nixpkgs.lib.nixosSystem {
        specialArgs = {inherit inputs;};
        modules = [host];
      };
    mkDarwin = host:
      nix-darwin.lib.darwinSystem {
        specialArgs = {inherit inputs;};
        modules = [host];
      };
  in {
    nixosConfigurations = {
      lovelace = mkNixos ./hosts/lovelace;
      pascal = mkNixos ./hosts/pascal;
    };
    darwinConfigurations.m5 = mkDarwin ./hosts/m5;
  };
}
