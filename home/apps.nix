{
  lib,
  pkgs,
  ...
}: let
  appSupport = "Library/Application Support";
  kicad = "Library/Preferences/kicad/10.0";

  # Apps that rewrite their own settings: each file is copied only if it is missing, so later
  # in-app changes stay local (copy them back into dotfiles/ to keep them).
  seeds = {
    ".config/karabiner/karabiner.json" = ../dotfiles/Karabiner/karabiner.json;
    ".config/qalculate/qalculate-qt.cfg" = ../dotfiles/apps/qalculate/qalculate-qt.cfg;
    ".arduinoIDE/settings.json" = ../dotfiles/apps/arduino/settings.json;
    ".arduinoIDE/arduino-cli.yaml" = ../dotfiles/apps/arduino/arduino-cli.yaml;
    "Library/Preferences/FreeCAD/user.cfg" = ../dotfiles/apps/freecad/user.cfg;
    "${appSupport}/org.inkscape.Inkscape/config/inkscape/preferences.xml" = ../dotfiles/apps/inkscape/preferences.xml;
    "${appSupport}/obs-studio/global.ini" = ../dotfiles/apps/obs/global.ini;
    "${appSupport}/obs-studio/user.ini" = ../dotfiles/apps/obs/user.ini;
    "${kicad}/kicad_common.json" = ../dotfiles/apps/kicad/kicad_common.json;
    "${kicad}/pcbnew.json" = ../dotfiles/apps/kicad/pcbnew.json;
    "${kicad}/eeschema.json" = ../dotfiles/apps/kicad/eeschema.json;
    "${kicad}/user.hotkeys" = ../dotfiles/apps/kicad/user.hotkeys;
    "${kicad}/colors/catppuccin-mocha.json" = ../dotfiles/apps/kicad/colors/catppuccin-mocha.json;
    "${kicad}/colors/user.json" = ../dotfiles/apps/kicad/colors/user.json;
  };
  seedFile = target: source: let
    dest = ''"$HOME"/${lib.escapeShellArg target}'';
  in ''
    if [ ! -e ${dest} ]; then
      mkdir -p "$(dirname ${dest})"
      cp ${source} ${dest}
      chmod u+w ${dest}
    fi
  '';
  seedScript = pkgs.writeShellScript "seed-app-settings" (lib.concatStrings (lib.mapAttrsToList seedFile seeds));

  desktoppr = "${pkgs.desktoppr}/bin/desktoppr";
  wallpaper = ../dotfiles/wallpaper.png;
in {
  home.activation = {
    seedAppSettings = lib.hm.dag.entryAfter ["writeBoundary"] ''
      run ${seedScript}
    '';
    # only when it differs; fails without a GUI session, which is ignored
    wallpaper = lib.hm.dag.entryAfter ["writeBoundary"] ''
      if [ "$(${desktoppr} 2>/dev/null | head -1)" != "${wallpaper}" ]; then
        run ${desktoppr} ${wallpaper} || true
      fi
    '';
  };

  # opened at login; Loop starts itself
  launchd.agents = lib.genAttrs ["CodexBar" "Maccy" "Vorssaint" "WhatsApp"] (app: {
    enable = true;
    config = {
      ProgramArguments = ["/usr/bin/open" "-a" app];
      RunAtLoad = true;
    };
  });
}
