_: {
  homebrew = {
    enable = true;
    # `re` only installs what is listed; `reup` upgrades (home/shell.nix)
    onActivation = {
      autoUpdate = false;
      upgrade = false;
      # cleanup = "uninstall";
    };
    # third-party taps must be trusted, or brew bundle refuses their packages
    taps = [
      {
        name = "Sikarugir-App/sikarugir";
        trusted = true;
      }
      {
        name = "furkankly/tap";
        trusted = true;
      }
    ];
    # "disabled" = Homebrew disabled the cask, the app is still installed here (see README)
    casks = [
      # system tools
      "loop"
      "vorssaint"
      "maccy"
      "hammerspoon"
      "karabiner-elements"
      "wacom-tablet"
      "keyboardcleantool"
      "macfuse"
      "pacifist"
      "tigervnc"
      "duet" # second display
      # "raspberry-pi-imager"

      # browsers and communication
      "google-chrome"
      "qutebrowser" # disabled
      "discord"

      # AI tools
      "claude"
      "claude-code"
      "codex" # login and usage source for CodexBar
      "codexbar"
      "antigravity"
      "antigravity-cli" # agy, quota refresh without the desktop app
      # "antigravity-ide"
      # "chatgpt"

      # electronics and CAD
      "kicad"
      "arduino-ide"
      "freecad"
      "blender"
      "inkscape"
      "chirp"
      # "thonny"
      # "processing"
      # "klayout"
      # "ghdl"
      # "ra3xdh/qucs-s/qucs-s@nightly"
      # "waveforms" # digilent
      # "autodesk-fusion"
      # "gerlero/openfoam/openfoam"

      # 3D printing
      "bambu-studio"
      "creality-print"
      # "orca-slicer"
      # "ultimaker-cura"
      # "uvtools" # disabled and not installed; see README

      # media and office
      "obs"
      "vlc"
      "gstreamer-runtime" # disabled
      "libreoffice"
      # "kdenlive"

      # Windows apps and games
      "Sikarugir-App/sikarugir/sikarugir"
      "wine-stable" # disabled
      "steam"
      "curseforge"
      "minecraft"
      # "epic-games"
      # "mythic"
      # "vmware-fusion"
      # "TheBoredTeam/boring-notch/boring-notch"
    ];
    # CLI tools live in home/packages.nix; these stay in Homebrew on purpose
    brews = [
      "mas"
      "inetutils" # g-prefixed, so macOS's own ping, hostname and ifconfig stay
      "mole" # broken in nixpkgs
      "winetricks" # goes with the Homebrew wine
      # Maxim SDK build libraries
      "libusb-compat"
      "libftdi"
      "hidapi"
      "libusb"
      "pkgconf"
      "libtiff" # also for its TIFF command line tools
      "tiger-vnc" # CLI tools; the cask has the app
      "furkankly/tap/zoetrope"
    ];
    masApps = {
      "whatsapp" = 310633997;
      "plash" = 1494023538;
      "pipifier" = 1160374471;
      "wireguard" = 1451685025;
      "microsoft-word" = 462054704;
      "keynote" = 409183694;
      "numbers" = 409203825;
      "pages" = 409201541;
      # "meshtastic" = 1586432531;
    };
  };
}
