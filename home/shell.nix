{
  config,
  lib,
  pkgs,
  ...
}: {
  programs = {
    zsh = {
      enable = true;
      dotDir = config.home.homeDirectory;
      enableCompletion = true;
      autosuggestion.enable = true;
      syntaxHighlighting.enable = true;
      # upgrade Homebrew packages and App Store apps; `;` so a failed cask doesn't skip mas
      # (zsh only: nushell aliases can't chain commands)
      shellAliases.reup = "brew update && brew upgrade --greedy; mas upgrade";
      profileExtra = ''
        eval "$(/opt/homebrew/bin/brew shellenv)"
      '';
      completionInit = ''
        zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'
        # fzf-tab replaces the completion menu
        zstyle ':completion:*' menu no
        autoload -Uz compinit && compinit
      '';
      plugins = [
        {
          name = "vi-mode";
          src = pkgs.zsh-vi-mode;
          file = "share/zsh-vi-mode/zsh-vi-mode.plugin.zsh";
        }
      ];
      initContent = lib.mkMerge [
        # init vi-mode while it is sourced, so it doesn't reset fzf's Ctrl-R and the bindings below
        (lib.mkOrder 550 "ZVM_INIT_MODE=sourcing")
        # fzf-tab: after compinit (570), before autosuggestions (700) wraps its widgets
        (lib.mkOrder 575 "source ${pkgs.zsh-fzf-tab}/share/fzf-tab/fzf-tab.plugin.zsh")
        ''
          # up/down arrow: search history for lines starting with what's typed
          autoload -U up-line-or-beginning-search down-line-or-beginning-search
          zle -N up-line-or-beginning-search
          zle -N down-line-or-beginning-search
          bindkey '^[[A' up-line-or-beginning-search
          bindkey '^[OA' up-line-or-beginning-search
          bindkey '^[[B' down-line-or-beginning-search
          bindkey '^[OB' down-line-or-beginning-search

          zstyle ':fzf-tab:complete:cd:*' fzf-preview 'ls --color $realpath'
          zstyle ':fzf-tab:complete:__zoxide_z:*' fzf-preview 'ls --color $realpath'

          krabby random
        ''
      ];
    };

    nushell = {
      enable = true;
      loadSessionVariables = true; # new 26.11 default; stateVersion 24.11 would keep it off
      settings = {
        show_banner = false;
        completions = {
          case_sensitive = false;
          quick = true; # auto-select the only completion
          partial = true; # fill in the common prefix
          algorithm = "fuzzy";
          # the completer itself comes from carapace below
          external = {
            enable = true;
            max_results = 100;
          };
        };
      };
    };
    # completions for nushell; zsh uses fzf-tab
    carapace = {
      enable = true;
      enableZshIntegration = false;
    };

    fzf.enable = true;
    eza = {
      enable = true;
      icons = "always";
    };
    zoxide = {
      enable = true;
      options = ["--cmd cd"];
    };
    direnv = {
      enable = true;
      nix-direnv.enable = true;
    };
    starship = {
      enable = true;
      settings.character = {
        success_symbol = "[🌵➜](bold green)";
        error_symbol = "[🌶️ ➜](bold red)";
      };
    };
    lazygit.enable = true;
    yazi = {
      enable = true;
      shellWrapperName = "yy";
    };
    btop = {
      enable = true;
      settings = {
        vim_keys = true;
        proc_sorting = "memory";
        update_ms = 2000;
      };
    };
  };
}
