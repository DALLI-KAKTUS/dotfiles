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
    # official Hermes Agent flake + Home Manager module (keeps its own pinned python/uv2nix)
    hermes-agent.url = "github:NousResearch/hermes-agent/v0.23.1";
  };

  outputs = {
    nixpkgs,
    nixpkgs-unstable,
    darwin,
    home-manager,
    nix-homebrew,
    hermes-agent,
    ...
  }: let
    system = "aarch64-darwin";
    user = "kaktus";
    pkgs-unstable = nixpkgs-unstable.legacyPackages.${system};
    # Upstream hermes-agent v0.23.1 pins a Linux pnpm-deps-hash; override only that hash for aarch64-darwin.
    hermesPkgs = import hermes-agent.inputs.nixpkgs {
      inherit system;
      overlays = [
        (_final: prev: {
          fetchPnpmDeps = args:
            prev.fetchPnpmDeps (args
              // prev.lib.optionalAttrs ((args.pname or "") == "hermes-agent") {
                hash = "sha256-c5SncErlf7IRWYj+b8MsAle7aplRt6Ip7rHWS037wzo=";
              });
        })
      ];
    };
    hermesPmPackages =
      hermesPkgs.lib.filterAttrs (_: hermesPkgs.lib.isDerivation)
      (hermesPkgs.callPackage "${hermes-agent}/nix/pm-packages.nix" {});
    hermes-agent-pkg =
      (hermesPkgs.callPackage "${hermes-agent}/nix/hermes-agent.nix" {
        inherit (hermes-agent.inputs) uv2nix pyproject-nix pyproject-build-systems;
        pmPackages = hermesPmPackages;
        extraDependencyGroups = [];
        rev = hermes-agent.rev or null;
        lastModified = hermes-agent.lastModified or null;
      }).override {
        defaultDependencyGroups = [
          "anthropic"
          "azure-identity"
          "bedrock"
          "daytona"
          "dingtalk"
          "edge-tts"
          "exa"
          "fal"
          "feishu"
          "firecrawl"
          "messaging"
          "modal"
          "parallel-web"
          "tts-premium"
          "vercel"
          "voice"
        ];
      };
  in {
    formatter.${system} = nixpkgs.legacyPackages.${system}.alejandra;

    darwinConfigurations.macOS = darwin.lib.darwinSystem {
      inherit system;
      specialArgs = {inherit pkgs-unstable hermes-agent-pkg;};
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
            extraSpecialArgs = {inherit pkgs-unstable hermes-agent-pkg;};
            users.${user}.imports = [
              hermes-agent.homeManagerModules.default
              ./home
            ];
          };
        }
      ];
    };
  };
}
