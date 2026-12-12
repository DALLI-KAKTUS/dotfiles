_: {
  imports = [
    ./packages.nix
    ./shell.nix
    ./nvim.nix
    ./tmux.nix
    ./kitty.nix
    ./git.nix
    ./opencode.nix
    ./apps.nix
    ./claude-code.nix
    ./qalculate.nix
    ./vscode.nix
    ./herdr.nix
    ./hermes.nix
    ./remote-agents.nix
  ];

  xdg.enable = true;
  programs.home-manager.enable = true;

  home = {
    stateVersion = "24.11"; # don't change
    shellAliases = {
      ".." = "cd ..";
      ":q" = "exit";
      re = "sudo darwin-rebuild switch --flake ~/Documents/nix#macOS";
    };
    sessionVariables = {
      EDITOR = "nvim";
      # vendor install (ST's installer puts it in the home folder), not managed by this flake
      STM32_PRG_PATH = "/Users/kaktus/STM32CubeProgrammer.app/Contents/Resources/bin";
    };
  };
}
