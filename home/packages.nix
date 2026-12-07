{
  lib,
  pkgs,
  ...
}: let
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

  # KiKit has to run in KiCad's own Python (it imports pcbnew); installed there on first use
  kikit = pkgs.writeShellScriptBin "kikit" ''
    py=/Applications/KiCad/KiCad.app/Contents/Frameworks/Python.framework/Versions/Current/bin/python3
    if ! "$py" -c 'import kikit' 2>/dev/null; then
      echo "kikit: installing KiKit into KiCad's Python (one time)" >&2
      "$py" -m pip install --user --quiet kikit || exit 1
    fi
    exec "$py" -m kikit.ui "$@"
  '';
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
    kikit

    # GUI apps
    openscad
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

  # CadQuery and build123d for FreeCAD's CadQuery workbench. The Homebrew FreeCAD bundles its
  # own Python, so they go from PyPI into that Python's user site; skipped without FreeCAD.
  # Pinned to one OpenCascade binding: build123d 0.11+ and ocp_gordon 0.2+ need a newer OCP.
  home.activation.freecadCadquery = lib.hm.dag.entryAfter ["writeBoundary"] ''
    py=/Applications/FreeCAD.app/Contents/Resources/bin/python
    if [ -x "$py" ] && ! "$py" -c 'from importlib.metadata import version as v; assert v("cadquery") == "2.7.0" and v("build123d") == "0.10.0"' 2>/dev/null; then
      echo "freecad: installing CadQuery and build123d into FreeCAD's Python" >&2
      run "$py" -m pip install --user --quiet "cadquery==2.7.0" "build123d==0.10.0" "ocp_gordon<0.2" || true
    fi
  '';
}
