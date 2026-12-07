{
  lib,
  pkgs-unstable,
  ...
}: let
  # model picker favorites, merged into the TUI's state file (see the activation below)
  favoriteModels = [
    {
      providerID = "anthropic";
      modelID = "claude-sonnet-5-5";
    }
    {
      providerID = "openrouter";
      modelID = "nvidia/nemotron-3-ultra-550b-a55b:free";
    }
    {
      providerID = "anthropic";
      modelID = "claude-fable-5-2";
    }
    {
      providerID = "claude-agent";
      modelID = "opus";
    }
    {
      providerID = "openai";
      modelID = "gpt-6.2-sol";
    }
  ];

  # vim keys plugin, packed from a pinned source so opencode doesn't download it at runtime
  vimcodeVersion = "0.19.2";
  vimcode =
    pkgs-unstable.runCommand "vimcode-${vimcodeVersion}.tgz" {
      src = pkgs-unstable.fetchFromGitHub {
        owner = "oribarilan";
        repo = "vimcode";
        rev = "v${vimcodeVersion}";
        hash = "sha256-semTl23YFmkSRV31Q1/AcbIjKXO7qgUBCqsYUtZYRIo=";
      };
    } ''
      mkdir package
      cp -r $src/package.json $src/LICENSE $src/README.md $src/src package/
      chmod -R u+w package
      tar --sort=name --owner=0 --group=0 --numeric-owner --mtime=@0 -cf - package | gzip -n > $out
    '';
in {
  programs.opencode = {
    enable = true;
    # unstable for newer releases; if it starts building locally, wait for the binary cache
    package = pkgs-unstable.opencode;
    settings = {
      autoupdate = false;
      # Claude subscription via the Claude Code login (once: `opencode auth login claude-agent`)
      model = "claude-agent/sonnet";
      # Fable needs usage credits, which the subscription doesn't have
      providers.claude-agent.models = {
        fable.disabled = true;
        claude-fable-5.disabled = true;
      };
      # GPT-6.2 is often missing from the stale catalog; remove once it is listed by default
      providers.openai.models = let
        gpt62 = name: {
          inherit name;
          releaseDate = "2026-11-17";
          capabilities = {
            tools = true;
            input = ["text" "image" "pdf"];
            output = ["text"];
            reasoning = {
              supported = true;
              effort = ["low" "medium" "high" "xhigh" "max"];
            };
          };
          limit = {
            context = 1050000;
            input = 922000;
            output = 128000;
          };
        };
      in {
        "gpt-6.2-sol" = gpt62 "GPT-6.2 Sol";
        "gpt-6.2-astra" = gpt62 "GPT-6.2 Astra";
      };
      # compact 1M-context models at ~200k; smaller models keep the default
      compaction.buffer = 800000;
    };
    cli = {
      theme.name = "catppuccin";
      plugins = [
        {
          package = "vimcode@file:${vimcode}";
          options.updateCheck = false;
        }
      ];
    };
  };

  # Each favorite is added once and recorded in nix-seeded-favorites.json, so favorites
  # removed or added in the TUI stay that way. Only `favorite` in model.json is touched.
  home.activation.opencodeFavorites = lib.hm.dag.entryAfter ["writeBoundary"] ''
    if [ -z "''${DRY_RUN:-}" ]; then
      dir="$HOME/.local/state/opencode"
      state="$dir/model.json"
      seeded="$dir/nix-seeded-favorites.json"
      mkdir -p "$dir"
      [ -s "$state" ] || echo '{}' > "$state"
      [ -s "$seeded" ] || echo '[]' > "$seeded"
      tmp="$(mktemp)"
      tmp_seeded="$(mktemp)"
      jq=${pkgs-unstable.jq}/bin/jq
      want='${builtins.toJSON favoriteModels}'
      dedup='def dedup: reduce .[] as $x ([]; if index([$x]) then . else . + [$x] end);'
      if "$jq" --argjson want "$want" --argjson seeded "$(cat "$seeded")" \
          "$dedup"' .favorite = (((.favorite // []) + ($want - $seeded)) | dedup)' "$state" > "$tmp" \
        && "$jq" -n --argjson want "$want" --argjson seeded "$(cat "$seeded")" \
          "$dedup"' ($seeded + $want) | dedup' > "$tmp_seeded"; then
        mv "$tmp" "$state"
        mv "$tmp_seeded" "$seeded"
      else
        rm -f "$tmp" "$tmp_seeded"
      fi
    fi
  '';
}
