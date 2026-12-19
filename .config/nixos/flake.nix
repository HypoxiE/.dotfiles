{
  description = "NixOS + Home Manager flake";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";

    home-manager = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nur.url = "github:nix-community/NUR";

    spicetify-nix.url = "github:Gerg-L/spicetify-nix";

    neu-nix.url = "github:ricardomaps/neu-nix";
    nixvim.url = "github:nix-community/nixvim";

    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = {
    #self,
    nixpkgs,
    home-manager,
    nur,
    spicetify-nix,
    neu-nix,
    nixvim,
    disko,
    zen-browser,
    sops-nix,
    ...
  }: let
    system = "x86_64-linux";
    pkgs = import nixpkgs {
      inherit system;
      overlays = [
        nur.overlays.default
        neu-nix.overlays.default
      ];
      config = {
        allowUnfree = true;
      };
    };

    mkHost = {hostname}:
      nixpkgs.lib.nixosSystem {
        inherit system pkgs;

        modules = [
          ./hosts/hardware-configuration.nix
          ./hosts/configuration.nix
          ./disko.nix

          disko.nixosModules.disko
          nixvim.nixosModules.nixvim
          home-manager.nixosModules.home-manager
          sops-nix.nixosModules.sops

          {
            _module.args.host = hostname;

            home-manager.useUserPackages = true;
            home-manager.backupFileExtension = "backup";

            home-manager.sharedModules = [
              spicetify-nix.homeManagerModules.default
              zen-browser.homeModules.beta
              sops-nix.homeManagerModules.sops
            ];

            home-manager.extraSpecialArgs = {
              inherit pkgs hostname spicetify-nix;
              host = hostname;
            };

            home-manager.users.hypoxie = {
              lib,
              config,
              pkgs,
              host,
              ...
            }:
              import ./home/hypoxie.nix {
                inherit lib config pkgs host spicetify-nix zen-browser;
              };
          }
        ];
      };
  in {
    nixosConfigurations = {
      laptop = mkHost {
        hostname = "hypoxlaptop";
      };
      pc = mkHost {
        hostname = "hynix";
      };
    };
  };
}
