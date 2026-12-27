{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    nix-darwin = {
      url = "github:nix-darwin/nix-darwin/nix-darwin-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-homebrew.url = "github:zhaofengli/nix-homebrew";
    homebrew-core = {
      url = "github:homebrew/homebrew-core";
      flake = false;
    };
    homebrew-cask = {
      url = "github:homebrew/homebrew-cask";
      flake = false;
    };
    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    tube = {
      url = "github:8charlie/tube";
      inputs.nixpkgs.follows = "nixpkgs";
    };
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
    self,
    nixpkgs,
    nix-darwin,
    ...
  }: let
    forSystems = f:
      nixpkgs.lib.genAttrs ["x86_64-linux" "aarch64-darwin"]
      (system: f nixpkgs.legacyPackages.${system});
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

    # Formats the whole repo except the generated hardware.nix files.
    formatter = forSystems (pkgs:
      pkgs.writeShellScriptBin "fmt" ''
        cd "''${PRJ_ROOT:-.}"
        exec ${pkgs.lib.getExe pkgs.alejandra} \
          --exclude ./hosts/lovelace/hardware.nix \
          --exclude ./hosts/pascal/hardware.nix \
          "$@" .
      '');

    checks = forSystems (pkgs: {
      formatting = pkgs.runCommand "formatting" {} ''
        PRJ_ROOT=${self} ${pkgs.lib.getExe self.formatter.${pkgs.stdenv.hostPlatform.system}} --check
        touch $out
      '';

      # `nix flake check` ignores darwinConfigurations. Taking the drvPath
      # evaluates m5 without building it, so this works on Linux too.
      m5 = pkgs.writeText "m5-evaluates" (
        builtins.unsafeDiscardStringContext self.darwinConfigurations.m5.system.drvPath
      );
    });
  };
}
