{
  description = "NixOS configuration with Illogical Impulse Hyprland";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    
    home-manager = {
      url = "github:nix-community/home-manager/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    illogical-flake = {
      url = "github:soymou/illogical-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    zen-browser = {
      url = "github:youwen5/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = inputs@{ self, nixpkgs, home-manager, illogical-flake, ... }: {
    nixosConfigurations.nixos = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      modules = [
        ./configuration.nix
        home-manager.nixosModules.home-manager
        {
          home-manager = {
            useGlobalPkgs = true;
            useUserPackages = true;
            backupFileExtension = "backup";
            extraSpecialArgs = { inherit inputs; };
            users.azpepoze = {
              imports = [ 
                illogical-flake.homeManagerModules.default 
                ./home.nix
              ];
            };
          };

          # Global NixOS Overlays
          nixpkgs.overlays = [
            (final: prev: {
              swww = prev.awww;
              foot = prev.runCommand "foot-dummy" {} "mkdir -p $out";
            })
          ];
        }
      ];
    };
  };
}
