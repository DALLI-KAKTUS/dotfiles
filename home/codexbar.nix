{
  lib,
  pkgs,
  ...
}: let
  codexbar = "/opt/homebrew/bin/codexbar";
  # UI preferences only; refresh and cost settings are left alone
  preferences = (pkgs.formats.json {}).generate "codexbar-preferences.json" {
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
  targets.darwin.defaults."com.steipete.codexbar" = {
    openCodeLocalHistoryEnabled = true; # local OpenCode costs under Codex
    mergedMenuLastSelectedWasOverview = true; # open the overview, not the last card
  };

  # config.json is app-owned and holds credentials, so it is edited in place, never generated
  home.activation.codexbarProviders = lib.hm.dag.entryAfter ["writeBoundary"] ''
    if [ -x ${codexbar} ]; then
      for p in claude antigravity opencode codex; do
        run ${codexbar} config enable --provider "$p"
      done
      run ${codexbar} config disable --provider openai
      # agy CLI refreshes Antigravity without the desktop app
      run ${codexbar} config set-source --provider antigravity --source cli
      run ${codexbar} config preferences import --file ${preferences}

      # the overview follows the provider order in config.json: put OpenCode after Antigravity
      config="$HOME/.config/codexbar/config.json"
      if [ -f "$config" ]; then
        tmp=$(mktemp "$config.XXXXXX")
        ${pkgs.jq}/bin/jq '.providers |= (
          (map(.id) | index("opencode")) as $o
          | (map(.id) | index("antigravity")) as $a
          | if $o and $a and $o < $a then .[$o] as $x | .[$o] = .[$a] | .[$a] = $x else . end
        )' "$config" > "$tmp" || { rm -f "$tmp"; exit 1; }
        if cmp -s "$config" "$tmp"; then rm "$tmp"; else run mv -f "$tmp" "$config"; fi
      fi
    fi
  '';
}
