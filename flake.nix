{
  description = "Home Manager configuration of jordan";

  inputs = {
    # Nix
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    nix-darwin = {
      url = "github:nix-darwin/nix-darwin/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Misc
    catppuccin.url = "github:catppuccin/nix";
    musnix = {
      url = "github:musnix/musnix";
    };
    mac-app-util.url = "github:hraban/mac-app-util";
  };

  outputs =
    {
      nixpkgs,
      nix-darwin,
      home-manager,
      catppuccin,
      mac-app-util,
      ...
    }@inputs:
    let
      pkgsSource =
        sys:
        import nixpkgs {
          system = sys;
          config.allowUnfree = true;
        };
    in
    {
      nixosConfigurations = {
        framework = nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          modules = [
            ./machines/framework/configuration.nix
          ];
        };

        xps15 = nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          modules = [
            ./machines/xps15/configuration.nix
          ];
        };

        dev1 = nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          modules = [
            ./machines/dev1/configuration.nix
          ];
        };

        xps13 = nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          modules = [
            ./machines/xps13/configuration.nix
          ];
        };

        dev-pc = nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          modules = [
            ./machines/dev-pc/configuration.nix
          ];
        };

        music = nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          modules = [
            ./machines/music/configuration.nix
            inputs.musnix.nixosModules.musnix
          ];
        };

      };

      darwinConfigurations = {
        air = nix-darwin.lib.darwinSystem {
          specialArgs = {
            inherit inputs;
          };
          modules = [
            ./machines/air/configuration.nix
            mac-app-util.darwinModules.default
          ];
        };
      };

      homeConfigurations = {
        "jordan@dev-pc" = home-manager.lib.homeManagerConfiguration {
          pkgs = pkgsSource "x86_64-linux";
          modules = [
            ./machines/dev-pc/home.nix
            catppuccin.homeModules.catppuccin
          ];
        };
        "jordan@xps15" = home-manager.lib.homeManagerConfiguration {
          pkgs = pkgsSource "x86_64-linux";
          modules = [
            ./machines/xps15/home.nix
            catppuccin.homeModules.catppuccin
          ];
        };
        "jordan@dev1" = home-manager.lib.homeManagerConfiguration {
          pkgs = pkgsSource "x86_64-linux";
          modules = [
            ./machines/dev1/home.nix
            catppuccin.homeModules.catppuccin
          ];
        };
        "jordan@framework" = home-manager.lib.homeManagerConfiguration {
          pkgs = pkgsSource "x86_64-linux";
          modules = [
            ./machines/framework/home.nix
            catppuccin.homeModules.catppuccin
          ];
        };
        "jordan@music" = home-manager.lib.homeManagerConfiguration {
          pkgs = pkgsSource "x86_64-linux";
          modules = [
            ./machines/music/home.nix
            catppuccin.homeModules.catppuccin
          ];
        };
        "jordan@air" = home-manager.lib.homeManagerConfiguration {
          pkgs = pkgsSource "aarch64-darwin";
          modules = [
            ./machines/air/home.nix
            catppuccin.homeModules.catppuccin
            mac-app-util.homeManagerModules.default
          ];
        };
        "paoletjo@80a9973215b3" = home-manager.lib.homeManagerConfiguration {
          pkgs = pkgsSource "aarch64-darwin";
          modules = [
            ./machines/amz/mac.nix
            catppuccin.homeModules.catppuccin
          ];
        };
        "paoletjo" = home-manager.lib.homeManagerConfiguration {
          pkgs = pkgsSource "x86_64-linux";
          modules = [
            ./machines/amz/linux.nix
            catppuccin.homeModules.catppuccin
          ];
        };
      };
    };
}
