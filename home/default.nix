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
    ./codexbar.nix
    ./qutebrowser.nix
    ./qalculate.nix
    ./vscode.nix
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
      # vendor install, not managed by this flake
      STM32_PRG_PATH = "/Applications/STMicroelectronics/STM32Cube/STM32CubeProgrammer/STM32CubeProgrammer.app/Contents/MacOs/bin";
    };
  };
}
