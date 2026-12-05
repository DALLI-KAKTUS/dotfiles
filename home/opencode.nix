{pkgs-unstable, ...}: let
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
    };
  };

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
