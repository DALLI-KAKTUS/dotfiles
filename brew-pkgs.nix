_: {
  homebrew = {
    enable = true;
    # `re` only installs what is listed; `reup` upgrades (home/shell.nix)
    onActivation = {
      autoUpdate = false;
      upgrade = false;
      cleanup = "none"; # keep manually installed apps, including the exceptions in README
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
      {
        name = "saffsanity/sill";
        trusted = true;
      }
    ];
    # Gatekeeper-disabled casks are excluded so fresh installs don't fail on them (see README).
    casks = [
      # system tools
      "loop"
      "vorssaint"
      "hammerspoon"
      "wacom-tablet"
      "macfuse"
      "pacifist"
      "tigervnc"
      "duet" # second display
      "saffsanity/sill/sill" # streams Mac windows to an iPhone or iPad
      # "raspberry-pi-imager"

      # browsers and communication
      "google-chrome"
      "discord"

      # AI tools
      "claude"
      "claude-code"
      "codex" # OpenAI coding agent for the terminal
      "antigravity"
      "antigravity-cli" # agy, Antigravity in the terminal
      "herdr-app" # Herdr desktop GUI for terminal workspaces and coding agents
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
      "libreoffice"
      # "kdenlive"

      # Windows apps and games
      "Sikarugir-App/sikarugir/sikarugir"
      "steam"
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
