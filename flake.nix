{
  description = "nix-darwin and home-manager configuration for my Mac";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.11";
    nixpkgs-unstable.url = "nixpkgs/nixos-unstable";
    darwin = {
      url = "github:nix-darwin/nix-darwin/nix-darwin-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # installs and pins Homebrew itself
    nix-homebrew.url = "github:zhaofengli/nix-homebrew";
  };

  outputs = {
    nixpkgs,
    nixpkgs-unstable,
    darwin,
    home-manager,
    nix-homebrew,
    ...
  }: let
    system = "aarch64-darwin";
    user = "kaktus";
    pkgs-unstable = nixpkgs-unstable.legacyPackages.${system};
  in {
    formatter.${system} = nixpkgs.legacyPackages.${system}.alejandra;

    darwinConfigurations.macOS = darwin.lib.darwinSystem {
      inherit system;
      specialArgs = {inherit pkgs-unstable;};
      modules = [
        ./brew-pkgs.nix
        ./darwin-settings.nix
        nix-homebrew.darwinModules.nix-homebrew
        {
          nix-homebrew = {
            enable = true;
            inherit user;
            autoMigrate = true; # take over an existing /opt/homebrew
          };
        }
        home-manager.darwinModules.home-manager
        {
          users.users.${user}.home = "/Users/${user}";
          home-manager = {
            useGlobalPkgs = true;
            useUserPackages = false;
            backupFileExtension = "hm-backup"; # move unmanaged files aside instead of failing
            extraSpecialArgs = {inherit pkgs-unstable;};
            users.${user}.imports = [./home];
          };
        }
      ];
    };
  };
}
