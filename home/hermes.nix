{
  config,
  lib,
  pkgs,
  hermes-agent-pkg,
  ...
}: let
  hermesHome = "${config.home.homeDirectory}/.hermes";
  obsidianVaultPath = "${config.home.homeDirectory}/Documents/Obsidian Vault";

  # Official Claude Pro/Max subscription provider plugin (uses local `claude` CLI login)
  claudeSubscriptionPlugin =
    pkgs.runCommand "claude-subscription-directsdk-experimental" {
      src = pkgs.fetchFromGitHub {
        owner = "NousResearch";
        repo = "hermes-official-plugins";
        rev = "6313fad5ddf2c060e7b16782f4860c0d5cdbfcac";
        hash = "sha256-YOosKpoykAR5tzmQaghEQajRDthfjqhrhI0JvXSP1YI=";
      };
    } ''
      cp -r "$src/claude-subscription-directsdk" "$out"
    '';

  hermesBrainSync = pkgs.writeShellScriptBin "hermes-brain-sync" ''
    set -eu

    export PATH="${lib.makeBinPath [pkgs.git pkgs.coreutils pkgs.gnused pkgs.gawk]}:/usr/bin:/bin"
    HERMES_HOME="''${HERMES_HOME:-$HOME/.hermes}"
    BRAIN_DIR="$HERMES_HOME/brain"
    HOST_LABEL="''${BRAIN_HOST_LABEL:-mac}"
    STATE_DIR="$HERMES_HOME/.brain-sync-state"

    [ -d "$BRAIN_DIR/.git" ] || exit 0
    mkdir -p "$STATE_DIR"

    FILES="memories/MEMORY.md memories/USER.md SOUL.md"

    sha_of() {
      if [ -f "$1" ]; then
        sha256sum "$1" | awk '{print $1}'
      else
        echo "MISSING"
      fi
    }

    # 1. Stage local edits made outside brain/ into brain/
    for rel in $FILES; do
      live="$HERMES_HOME/$rel"
      repo="$BRAIN_DIR/$rel"
      mark="$STATE_DIR/$(echo "$rel" | tr '/' '_').sha"
      live_sha="$(sha_of "$live")"
      repo_sha="$(sha_of "$repo")"
      last_sha="$(cat "$mark" 2>/dev/null || echo "")"
      if [ "$live_sha" != "MISSING" ] && [ "$live_sha" != "$repo_sha" ] && [ "$live_sha" != "$last_sha" ]; then
        mkdir -p "$(dirname "$repo")"
        cp "$live" "$repo"
      fi
    done

    cd "$BRAIN_DIR"
    git add -A
    if ! git diff --cached --quiet; then
      git commit -m "sync(''${HOST_LABEL}): $(date -u +%Y-%m-%dT%H:%M:%SZ)"
    fi

    # 2. Pull remote changes cleanly (exit 0 gracefully if offline)
    if ! git fetch origin main 2>/dev/null; then
      exit 0
    fi
    if ! git pull --rebase --autostash origin main; then
      git rebase --abort 2>/dev/null || true
      git pull --no-rebase -X ours --no-edit origin main
    fi

    # 3. Push if ahead
    git push origin main

    # 4. Copy updated repo files back to live paths atomically and record synced hashes
    for rel in $FILES; do
      live="$HERMES_HOME/$rel"
      repo="$BRAIN_DIR/$rel"
      mark="$STATE_DIR/$(echo "$rel" | tr '/' '_').sha"
      repo_sha="$(sha_of "$repo")"
      live_sha="$(sha_of "$live")"
      if [ "$repo_sha" != "MISSING" ] && [ "$repo_sha" != "$live_sha" ]; then
        mkdir -p "$(dirname "$live")"
        tmp="''${live}.sync.$$"
        cp "$repo" "$tmp"
        chmod 600 "$tmp"
        mv "$tmp" "$live"
      fi
      printf '%s\n' "$repo_sha" > "$mark"
    done
  '';

  hermesBrainSetup = pkgs.writeShellScript "hermes-brain-setup" ''
    set -eu
    export PATH="${lib.makeBinPath [pkgs.git pkgs.coreutils]}:/usr/bin:/bin"

    HERMES_HOME="${hermesHome}"
    BRAIN_DIR="$HERMES_HOME/brain"

    mkdir -p "$HERMES_HOME/memories" "$HERMES_HOME/skills" "$HERMES_HOME/.brain-sync-state"

    # 1. Bootstrap hermes-brain.git clone (only if ~/.ssh/server is present and clone missing)
    if [ ! -d "$BRAIN_DIR/.git" ] && [ -f "$HOME/.ssh/server" ]; then
      rm -rf "$BRAIN_DIR"
      if GIT_SSH_COMMAND="ssh -i $HOME/.ssh/server -o IdentitiesOnly=yes -o BatchMode=yes -o ConnectTimeout=10" \
        git clone ssh://git@213.202.208.121/srv/git/hermes-brain.git "$BRAIN_DIR" 2>/dev/null; then
        git -C "$BRAIN_DIR" config --local core.sshCommand \
          "ssh -i $HOME/.ssh/server -o IdentitiesOnly=yes -o BatchMode=yes"
        git -C "$BRAIN_DIR" config --local user.name "Hermes Mac"
        git -C "$BRAIN_DIR" config --local user.email "hermes-mac@dalli-kaktus.tr"
      fi
    fi

    # 2. Ensure brain symlinks and seed missing live memory files
    if [ -d "$BRAIN_DIR/.git" ]; then
      if [ -d "$HERMES_HOME/plans" ] && [ ! -L "$HERMES_HOME/plans" ]; then
        rmdir "$HERMES_HOME/plans" 2>/dev/null || true
      fi
      if [ ! -e "$HERMES_HOME/plans" ] || [ -L "$HERMES_HOME/plans" ]; then
        ln -sfn "$BRAIN_DIR/plans" "$HERMES_HOME/plans"
      fi
      ln -sfn "$BRAIN_DIR/skills" "$HERMES_HOME/skills/shared"

      for rel in memories/MEMORY.md memories/USER.md SOUL.md; do
        if [ ! -f "$HERMES_HOME/$rel" ] && [ -f "$BRAIN_DIR/$rel" ]; then
          mkdir -p "$(dirname "$HERMES_HOME/$rel")"
          cp "$BRAIN_DIR/$rel" "$HERMES_HOME/$rel"
          chmod 600 "$HERMES_HOME/$rel"
          sha256sum "$BRAIN_DIR/$rel" | awk '{print $1}' > "$HERMES_HOME/.brain-sync-state/$(echo "$rel" | tr '/' '_').sha"
        fi
      done
    fi
  '';
in {
  programs.hermes-agent = {
    enable = true;
  };

  services.hermes-agent = {
    enable = true;
    package = hermes-agent-pkg;
    gateway.enable = false;
    inherit hermesHome;
    workingDirectory = "${config.home.homeDirectory}/Documents/Workspace";
    extraPlugins = [claudeSubscriptionPlugin];
    environment = {
      OBSIDIAN_VAULT_PATH = obsidianVaultPath;
      CLAUDE_SUBSCRIPTION_DIRECTSDK_COMMAND = "/opt/homebrew/bin/claude";
    };
    # Optional local secrets file outside Git (e.g. API keys); ignored if absent.
    environmentFiles = ["${config.home.homeDirectory}/Documents/nix/secrets/hermes.env"];
    settings = {
      model = {
        default = "gpt-6.2-sol";
        provider = "openai-codex";
        base_url = "https://chatgpt.com/backend-api/codex";
      };
      memory = {
        memory_enabled = true;
        user_profile_enabled = true;
        prefetch_spill_enabled = false;
        memory_char_limit = 2200;
        user_char_limit = 1375;
      };
      terminal = {
        backend = "local";
        timeout = 180;
      };
      plugins.enabled = [
        "herdr-agent-state"
        "claude-subscription-directsdk-experimental"
      ];
    };
  };

  home = {
    packages = [hermesBrainSync];

    shellAliases = {
      hermes-vps = "ssh -t vps 'sudo docker exec -it -u hermes -e HOME=/opt/data hermes hermes --tui -c'";
    };

    activation.hermesBrainSetup = lib.hm.dag.entryAfter ["hermesAgentSetup"] ''
      if [ -z "''${DRY_RUN:-}" ]; then
        run ${hermesBrainSetup}
      fi
    '';
  };

  launchd.agents.hermes-brain-sync = {
    enable = true;
    config = {
      ProgramArguments = ["${hermesBrainSync}/bin/hermes-brain-sync"];
      RunAtLoad = true;
      StartInterval = 300;
      StandardOutPath = "${config.home.homeDirectory}/Library/Logs/hermes-brain-sync.log";
      StandardErrorPath = "${config.home.homeDirectory}/Library/Logs/hermes-brain-sync.log";
    };
  };
}
