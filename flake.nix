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

  outputs = inputs@{ self, nixpkgs, home-manager, illogical-flake, zen-browser, ... }: {
    nixosConfigurations.nixos = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      modules = [
        # remove foot
        ({ pkgs, ... }: {
          nixpkgs.overlays = [
            (final: prev: {
              swww = prev.awww;
              foot = prev.runCommand "foot-dummy" {} "mkdir -p $out";
            })
          ];
        })
        ./configuration.nix
        home-manager.nixosModules.home-manager
        {
          home-manager.useGlobalPkgs = true;
          home-manager.useUserPackages = true;
          home-manager.backupFileExtension = "backup";
          home-manager.extraSpecialArgs = { inherit inputs; };
          home-manager.users.azpepoze = {
            imports = [ 
              illogical-flake.homeManagerModules.default 
              ./home.nix
            ];
          };
        }
      ];
    };
  };
}
