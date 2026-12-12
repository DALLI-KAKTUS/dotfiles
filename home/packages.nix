{pkgs, ...}: let
  py = pkgs.python313Packages;
  jupyter-mimetypes = py.buildPythonPackage {
    pname = "jupyter-mimetypes";
    version = "0.3.0";
    format = "wheel";
    src = pkgs.fetchurl {
      url = "https://files.pythonhosted.org/packages/b3/a5/2d62a4cc7f82fae16c64f7bb0973909ee870a359a7c0b7c38753c85a2d56/jupyter_mimetypes-0.3.0-py3-none-any.whl";
      hash = "sha256-KlvkZTCmRsOhvniaIPz/8ecsYywbHKXTamTwQ12dKvE=";
    };
    dependencies = with py; [
      ipython
      typing-extensions
    ];
  };
  jupyter-kernel-client = py.buildPythonPackage {
    pname = "jupyter-kernel-client";
    version = "0.9.0";
    format = "wheel";
    src = pkgs.fetchurl {
      url = "https://files.pythonhosted.org/packages/7a/68/287315ba355aa93bda2e344de5febc45e6de1b47d8f4a5b69400b24cfdfd/jupyter_kernel_client-0.9.0-py3-none-any.whl";
      hash = "sha256-d6y48vc42XYl1r0B7ozyHE1ZeQt7pGQQhxLbOHBBbyA=";
    };
    dependencies = with py; [
      jupyter-client
      jupyter-core
      jupyter-mimetypes
      requests
      traitlets
      typing-extensions
      websocket-client
    ];
  };
  google-colab-cli = py.buildPythonApplication {
    pname = "google-colab-cli";
    version = "0.8.1";
    format = "wheel";
    src = pkgs.fetchurl {
      url = "https://files.pythonhosted.org/packages/9c/d2/0dbeb2f3951169c85f22746c886fc500aab012d3cde71333a96457addbf1/google_colab_cli-0.8.1-py3-none-any.whl";
      hash = "sha256-6ny4pqLsM6wCOU3HvorNEcofMUROH6UpgT6CmKHQsp4=";
    };
    dependencies = with py; [
      click
      filelock
      google-auth-oauthlib
      google-auth
      html2text
      jupyter-kernel-client
      keyring
      nbformat
      packaging
      prompt-toolkit
      pydantic
      pygments
      requests
      rich
      typer
      typing-extensions
      websocket-client
    ];
  };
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
    google-colab-cli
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
    mpv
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
