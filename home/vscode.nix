{pkgs, ...}: {
  # for PlatformIO; extensions installed inside VS Code are kept alongside these
  programs.vscode = {
    enable = true;
    profiles.default.extensions = with pkgs.vscode-extensions; [
      platformio.platformio-vscode-ide
      ms-vscode.cpptools
      vscodevim.vim
      catppuccin.catppuccin-vsc
      catppuccin.catppuccin-vsc-icons
    ];
  };
}
