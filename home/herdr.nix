{
  config,
  lib,
  pkgs,
  ...
}: let
  herdr = pkgs.stdenvNoCC.mkDerivation rec {
    pname = "herdr";
    version = "0.9.5";
    src = pkgs.fetchurl {
      url = "https://github.com/herdrdev/herdr/releases/download/v${version}/herdr-macos-aarch64";
      hash = "sha256-+3fCIyoFqANUITgsiUOS9BdOTjihjkivPdApAVfDp+I=";
    };
    dontUnpack = true;
    installPhase = ''
      runHook preInstall
      install -Dm755 "$src" "$out/bin/herdr"
      runHook postInstall
    '';
  };

  # Declarative Herdr TUI settings merged into writable ~/.config/herdr/config.toml on every `re`.
  herdrSettings = {
    onboarding = false;
    ui = {
      status_indicators = "symbols";
      toast.delivery = "terminal";
    };
  };

  # Saved SSH machines merged by id into ~/.local/state/herdr/client/endpoints.json.
  vpsMachineId = "c660805133277c84597980c70fb54bc8";
  herdrSshMachines = [
    {
      id = vpsMachineId;
      label = "VPS";
      target = "vps";
      session = "default";
      enabled = true;
    }
  ];
  vpsSshMetadata = {
    version = 1;
    target = "vps";
    session = "default";
    metadata = {
      os = "linux";
      executable = "/home/dalli-kaktus/.local/bin/herdr";
    };
  };

  # Official Catppuccin Mocha palette (with Peach #fab387 accent, matching home/kitty.nix)
  catppuccinMochaTheme = {
    background = "#1e1e2e";
    foreground = "#cdd6f4";
    selection = "#45475a";
    cursor = "#f5e0dc";
    ansi = [
      "#45475a"
      "#f38ba8"
      "#a6e3a1"
      "#f9e2af"
      "#89b4fa"
      "#f5c2e7"
      "#94e2d5"
      "#bac2de"
      "#585b70"
      "#f38ba8"
      "#a6e3a1"
      "#f9e2af"
      "#89b4fa"
      "#f5c2e7"
      "#94e2d5"
      "#a6adc8"
    ];
    colors = {
      background = "#1e1e2e";
      chrome = "#11111b";
      surface = "#181825";
      popover = "#1e1e2e";
      raised = "#313244";
      hover = "#313244";
      border = "#313244";
      input = "#181825";
      foreground = "#cdd6f4";
      muted = "#a6adc8";
      dim = "#6c7086";
      accent = "#fab387";
      accent_foreground = "#1e1e2e";
      ring = "#fab387";
      working = "#f9e2af";
      blocked = "#f38ba8";
      done = "#a6e3a1";
      idle = "#6c7086";
      unknown = "#6c7086";
    };
  };

  # Declarative Herdr.app GUI settings merged into writable ~/.config/herdr-app/settings.json.
  herdrAppSettings = {
    appearance = "dark";
    theme = "catppuccin-mocha";
    font = "VictorMono Nerd Font Mono";
    font_size = 14;
    option_as_alt = "on";
    telemetry = false;
  };

  # Saved SSH machines for Herdr.app / herdr-core (~/.local/state/herdr-core/default/machines.json).
  herdrCoreMachines = [
    {
      name = "vps";
      target = "vps";
      via = false;
      temporary = false;
      session = null;
      id = "082c8408be50d20b6743b6bcbe0cb6a3";
      host = "vps2651538";
      version = "0.1.23";
      keeps_running_after_logout = true;
      logout_linger_user = "dalli-kaktus";
    }
  ];

  tomlFormat = pkgs.formats.toml {};
  herdrSettingsFile = tomlFormat.generate "herdr-settings.toml" herdrSettings;
  herdrMachinesJson = builtins.toJSON herdrSshMachines;
  vpsMetadataFile = pkgs.writeText "herdr-vps-metadata.json" (builtins.toJSON vpsSshMetadata);
  herdrAppSettingsJson = builtins.toJSON herdrAppSettings;
  herdrCoreMachinesJson = builtins.toJSON herdrCoreMachines;
  herdrHcSkillDir = ../dotfiles/skills/herdr-hc;

  # Community pixel-art Office layout (herdr.dev/layouts/zuccs/herdr-office-layout--office)
  herdrOfficeLayout = pkgs.fetchFromGitHub {
    owner = "zuccs";
    repo = "herdr-office-layout";
    rev = "773ff6c059f86450027448e22d15ffe5ad9c2ab9";
    hash = "sha256-idheZvqRquh4pY9aRorjl4g6kOMve0YQHYZf3lXcJ0s=";
  };

  herdrApplyConfig = pkgs.writeShellScript "herdr-apply-config" ''
    set -eu
    export PATH="${lib.makeBinPath [pkgs.yq-go pkgs.jq pkgs.coreutils]}:/usr/bin:/bin"

    CFG_DIR="${config.xdg.configHome}/herdr"
    CFG_FILE="$CFG_DIR/config.toml"
    APP_DIR="${config.xdg.configHome}/herdr-app"
    APP_SETTINGS="$APP_DIR/settings.json"
    STATE_DIR="${config.xdg.stateHome}/herdr/client"
    META_DIR="$STATE_DIR/ssh-metadata"
    ENDPOINTS_FILE="$STATE_DIR/endpoints.json"

    mkdir -p "$CFG_DIR" "$APP_DIR" "$META_DIR"

    # 1. Merge declarative TUI settings into writable ~/.config/herdr/config.toml
    [ -s "$CFG_FILE" ] || printf 'onboarding = false\n' > "$CFG_FILE"
    tmp_cfg="$(mktemp "$CFG_DIR/config.toml.nix.XXXXXX")"
    if yq -p toml -o toml eval-all 'select(fileIndex == 0) * select(fileIndex == 1)' \
      "$CFG_FILE" "${herdrSettingsFile}" > "$tmp_cfg"; then
      mv "$tmp_cfg" "$CFG_FILE"
    else
      rm -f "$tmp_cfg"
    fi

    # 2. Merge declarative SSH machines into ~/.local/state/herdr/client/endpoints.json
    [ -s "$ENDPOINTS_FILE" ] || printf '{"version":1,"ssh":[]}\n' > "$ENDPOINTS_FILE"
    tmp_ep="$(mktemp "$STATE_DIR/endpoints.json.nix.XXXXXX")"
    if jq --argjson want '${herdrMachinesJson}' '
      .version = (.version // 1)
      | .ssh = (
          ((.ssh // []) | map(select(.id as $id | ($want | map(.id) | index($id)) | not)))
          + $want
        )
    ' "$ENDPOINTS_FILE" > "$tmp_ep"; then
      mv "$tmp_ep" "$ENDPOINTS_FILE"
    else
      rm -f "$tmp_ep"
    fi

    # 3. Seed VPS remote metadata if missing
    meta_file="$META_DIR/${vpsMachineId}.json"
    if [ ! -f "$meta_file" ]; then
      cp "${vpsMetadataFile}" "$meta_file"
      chmod 644 "$meta_file"
    fi

    # 4. Merge declarative Herdr.app GUI settings into writable ~/.config/herdr-app/settings.json
    [ -s "$APP_SETTINGS" ] || printf '{}\n' > "$APP_SETTINGS"
    tmp_app="$(mktemp "$APP_DIR/settings.json.nix.XXXXXX")"
    if jq --argjson want '${herdrAppSettingsJson}' '. * $want' "$APP_SETTINGS" > "$tmp_app"; then
      mv "$tmp_app" "$APP_SETTINGS"
    else
      rm -f "$tmp_app"
    fi

    # 5. Merge declarative Herdr.app / herdr-core SSH machines into machines.json
    CORE_DIR="${config.xdg.stateHome}/herdr-core/default"
    CORE_MACHINES="$CORE_DIR/machines.json"
    mkdir -p "$CORE_DIR"
    chmod 700 "$CORE_DIR"
    [ -s "$CORE_MACHINES" ] || printf '[]\n' > "$CORE_MACHINES"
    tmp_cm="$(mktemp "$CORE_DIR/machines.json.nix.XXXXXX")"
    if jq --argjson want '${herdrCoreMachinesJson}' '
      ((. // []) | map(select(.name as $n | ($want | map(.name) | index($n)) | not))) + $want
    ' "$CORE_MACHINES" > "$tmp_cm"; then
      chmod 600 "$tmp_cm"
      mv "$tmp_cm" "$CORE_MACHINES"
    else
      rm -f "$tmp_cm"
    fi
  '';
in {
  xdg.configFile = {
    "herdr-app/themes/catppuccin-mocha.json".text = builtins.toJSON catppuccinMochaTheme;
    "herdr-app/layouts/office.json".source = "${herdrOfficeLayout}/office/layouts/office.json";
    "herdr-app/layouts/office.svg".source = "${herdrOfficeLayout}/office/layouts/office.svg";
    "herdr-app/mods/office".source = "${herdrOfficeLayout}/office/mods/office";
    "opencode/skills/herdr-hc".source = herdrHcSkillDir;
  };

  home = {
    packages = [herdr];

    # Install the Herdr Core (`hc`) orchestration skill for all Mac AI agents.
    file = {
      ".gemini/config/skills/herdr-hc".source = herdrHcSkillDir;
      ".claude/skills/herdr-hc".source = herdrHcSkillDir;
      ".codex/skills/herdr-hc".source = herdrHcSkillDir;
      ".hermes/skills/herdr-hc".source = herdrHcSkillDir;
      ".agents/skills/herdr-hc".source = herdrHcSkillDir;
    };

    activation.herdrConfig = lib.hm.dag.entryAfter ["writeBoundary"] ''
      if [ -z "''${DRY_RUN:-}" ]; then
        run ${herdrApplyConfig}
      fi
    '';
  };
}
