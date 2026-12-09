{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";
    lanzaboote = {
      url = "github:nix-community/lanzaboote";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };
    dms = {
      url = "github:AvengeMedia/DankMaterialShell/stable";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-darwin = {
      # Keep Darwin on the same release as nixpkgs and Home Manager.
      url = "github:nix-darwin/nix-darwin/nix-darwin-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-homebrew.url = "github:zhaofengli/nix-homebrew";
    home-manager = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # after pushing a change there, `nix flake update tube`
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
