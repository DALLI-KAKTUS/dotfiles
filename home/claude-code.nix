_: {
  programs.claude-code = {
    enable = true;
    package = null; # the CLI comes from the claude-code cask
    # merge these into a writable settings.json, so changes made in the app keep working
    mutableSettings = true;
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
  };
}
