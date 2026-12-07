{ pkgs, lib, ... }:
let
  settings = {
    model = "claude-opus-5-5";
    theme = "auto";
    editorMode = "vim";
    agentPushNotifEnabled = true;
    modelSettings = {
      claude-opus-5.effortLevel = "low";
      claude-opus-5-5.effortLevel = "high";
    };
    enabledPlugins."pyright-lsp@claude-plugins-official" = true;
    # no Claude attribution in commits and PRs
    attribution = {
      commit = "";
      pr = "";
    };
    includeCoAuthoredBy = false;
  };
  settingsFile = (pkgs.formats.json { }).generate "claude-settings.json" settings;
in
{
  programs.claude-code = {
    enable = true;
    package = null; # the CLI comes from the claude-code cask
  };

  # settings.json is copied as a writable file instead of a read-only store link,
  # so changes made inside Claude Code (/config, model, effort level) work;
  # they are overwritten by the values above on every switch
  home.activation.claudeCodeSettings = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    run mkdir -p "$HOME/.claude"
    run rm -f "$HOME/.claude/settings.json"
    run install -m 644 ${settingsFile} "$HOME/.claude/settings.json"
  '';
}
