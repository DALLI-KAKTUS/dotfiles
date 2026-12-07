{lib, pkgs, ...}: let
  # Only the UI choices below are imported; existing refresh and cost settings stay intact.
  preferencesFile = (pkgs.formats.json {}).generate "codexbar-preferences.json" {
    version = 1;
    preferences = {
      mergeIcons = true;
      mergeIconsStacked = false;
      mergedOverviewLayout = "compact";
      mergedOverviewSelectedProviders = ["codex" "claude" "antigravity" "opencode"];
      paceVisible = false;
    };
  };
in {
  # CodexBar owns its writable config.json, which can contain API keys and cookies.
  # Set only non-secret provider toggles here; never put credentials in the Nix store.
  home.activation.codexbarProviders = lib.hm.dag.entryAfter ["writeBoundary"] ''
    # A user preference, not a credential. Enables device-local OpenAI-backed
    # OpenCode cost rows under Codex; it does not alter Codex subscription quotas.
    run /usr/bin/defaults write com.steipete.codexbar openCodeLocalHistoryEnabled -bool true
    # Open the compact four-provider overview instead of the last provider card.
    run /usr/bin/defaults write com.steipete.codexbar mergedMenuLastSelectedWasOverview -bool true
    if [ -x /opt/homebrew/bin/codexbar ]; then
      run /opt/homebrew/bin/codexbar config enable --provider claude
      run /opt/homebrew/bin/codexbar config enable --provider antigravity
      # Prefer the signed-in agy CLI so the desktop app need not remain open.
      run /opt/homebrew/bin/codexbar config set-source --provider antigravity --source cli
      run /opt/homebrew/bin/codexbar config disable --provider openai
      run /opt/homebrew/bin/codexbar config enable --provider opencode
      run /opt/homebrew/bin/codexbar config enable --provider codex
      run /opt/homebrew/bin/codexbar config preferences import --file ${preferencesFile}

      # Overview follows the provider order in CodexBar's writable config, not
      # mergedOverviewSelectedProviders. Move OpenCode after Antigravity while
      # retaining each entire provider object (including its local credentials).
      config="$HOME/.config/codexbar/config.json"
      if [ -f "$config" ]; then
        tmp=$(mktemp "$HOME/.config/codexbar/.config.json.XXXXXX")
        chmod 600 "$tmp"
        if ${pkgs.jq}/bin/jq '
          .providers |= (
            (map(.id) | index("opencode")) as $openCode
            | (map(.id) | index("antigravity")) as $antigravity
            | if $openCode != null and $antigravity != null and $openCode < $antigravity then
                . as $providers
                | .[$openCode] = $providers[$antigravity]
                | .[$antigravity] = $providers[$openCode]
              else . end
          )
        ' "$config" > "$tmp"; then
          if ! cmp -s "$config" "$tmp"; then
            run mv -f "$tmp" "$config"
          else
            run rm "$tmp"
          fi
        else
          run rm "$tmp"
          exit 1
        fi
      fi
    fi
  '';
}
