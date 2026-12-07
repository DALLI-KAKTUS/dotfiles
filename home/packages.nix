{pkgs, ...}: let
  py = pkgs.python313Packages;
  # gds3xtrude (GDS to OpenSCAD) and the solidpython 1.x it needs aren't in nixpkgs
  solidpython = py.buildPythonPackage rec {
    pname = "solidpython";
    version = "1.1.3";
    format = "wheel";
    src = pkgs.fetchPypi {
      inherit pname version format;
      dist = "py3";
      python = "py3";
      hash = "sha256-BiiZuorvPj5pN21M0QbebPx1kAKpe3i5py1+6St9i5Y=";
    };
    dependencies = with py; [euclid3 ply prettytable pypng];
    pythonRelaxDeps = true; # pins old PrettyTable and pypng; newer ones work
  };
  gds3xtrude = py.buildPythonPackage rec {
    pname = "gds3xtrude";
    version = "0.0.13";
    pyproject = true;
    src = pkgs.fetchPypi {
      inherit pname version;
      hash = "sha256-bAraBuIPZaQABt3nINr8qkM/UTl/nK8HMtdnS1B6GRk=";
    };
    build-system = [py.setuptools];
    dependencies = [solidpython];
  };
  # openscad-unstable names its CLI `openscad-unstable`; also provide the usual `openscad`
  openscadCurrent = pkgs.symlinkJoin {
    name = "openscad-current";
    paths = [pkgs.openscad-unstable];
    postBuild = "ln -s $out/bin/openscad-unstable $out/bin/openscad";
  };
in {
  home.packages = with pkgs; [
    # CLI tools
    krabby
    fastfetch
    asciiquarium-transparent
    cbonsai
    tree
    fd
    ncdu
    nh
    duf
    sd
    bat
    age
    ripgrep
    ripgrep-all
    tldr
    dos2unix
    wget
    ed
    exif
    zip
    unzip
    p7zip
    sshfs-fuse
    devenv
    figlet
    cowsay
    cava
    gnuplot
    #baobab

    # embedded and build tools
    cmake
    ninja
    bear
    dfu-util
    platformio-core
    qdmr
    wireguard-tools
    gcc-arm-embedded
    esptool

    # GUI apps
    openscadCurrent # openscad-unstable (Manifold-based); the 2021.01 release is years old
    rar
    mpv # qutebrowser's ,m plays the hinted link here
    obsidian
    qalculate-qt
    logisim-evolution
    #printrun
    #logisim
    #gtkwave
    #audacity
    #gimp
    #zathura
    #firebird-emu
    #gnuradio

    # dev
    tectonic
    #nodejs_22
    (python313.withPackages (ps:
      with ps; [
        pyserial # esptool needs it for ESP32
        scipy
        pandas
        matplotlib
        scikit-learn
        uv
        intelhex
        pyusb
        ezdxf
        ipython
        gds3xtrude
      ]))

    # language servers
    lua-language-server
    typescript-language-server
    solargraph
    vscode-langservers-extracted # html
    nil
    vhdl-ls
    svls
    pyright

    # formatters
    stylua
    black
    isort
    prettierd
    prettier
    rustfmt
    alejandra
  ];
  programs.java.enable = true;
}
