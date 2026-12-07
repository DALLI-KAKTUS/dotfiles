{
  lib,
  pkgs-unstable,
  ...
}: let
  # Favorites shown in the model picker. The TUI keeps them in a mutable state file together
  # with recents and variants, so they are merged in on every switch (see the activation below).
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

  # Vim keys (opencode has no vim mode of its own). The tarball is built here from a
  # hash-pinned source so opencode doesn't download the plugin at runtime; to update,
  # change version and hash. v2 support is experimental in the plugin.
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
    # The Darwin build comes from the binary cache. If a bump makes it build locally again
    # (node_modules hash mismatch, Bun certificate errors in the sandbox), check
    #   nix build --dry-run nixpkgs/nixos-unstable#opencode
    # and wait for it to say "will be fetched", or override node_modules' outputHash/preBuild.
    package = pkgs-unstable.opencode;
    settings = {
      autoupdate = false;
      # Claude subscription: the built-in claude-agent provider that uses the Claude Code login
      # (once: `opencode auth login claude-agent`)
      model = "claude-agent/sonnet";
      # Fable doesn't work on the subscription ("requires usage credits")
      providers.claude-agent.models = {
        fable.disabled = true;
        claude-fable-5.disabled = true;
      };
      # GPT-6.2 is on models.dev but the service's catalog refresh often fails (DNS errors in
      # the log), leaving the stale build-time catalog. Define the models here so they always
      # show up; remove once the openai catalog lists them by default.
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
      # Compact 1M-context models at ~200k instead of the default ~850k, since every step
      # resends the whole context. A buffer larger than a model's window is ignored, so
      # 200k-window models keep the default 15%.
      compaction.buffer = 800000;
    };
  };

  # Adds each favorite from the list above once. The ones already seeded are recorded in
  # nix-seeded-favorites.json, so a favorite removed in the TUI stays removed and favorites
  # added in the TUI are kept. A new entry in the list is added on the next switch.
  # Only `favorite` is touched; `recent` and `variant` in the same file are left alone.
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

  # v2 loads plugins from cli.json; the home-manager module has no option for it
  xdg.configFile."opencode/cli.json".text = builtins.toJSON {
    theme.name = "catppuccin";
    plugins = [
      {
        package = "vimcode@file:${vimcode}";
        options.updateCheck = false;
      }
    ];
  };
}
