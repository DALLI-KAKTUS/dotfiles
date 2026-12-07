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
      # `re` doesn't upgrade Homebrew packages or App Store apps (see brew-pkgs.nix); zsh-only
      # since nushell aliases can't chain commands. `;` so one failed cask doesn't skip mas.
      shellAliases.reup = "brew update && brew upgrade --greedy; mas upgrade";
      profileExtra = ''
        eval "$(/opt/homebrew/bin/brew shellenv)"
      '';
      # compinit has to run before fzf-tab is sourced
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
        # zsh-vi-mode resets key bindings when it initializes; doing that while it is
        # sourced (instead of on the first prompt) keeps fzf's Ctrl-R and the bindings below
        (lib.mkOrder 550 "ZVM_INIT_MODE=sourcing")
        # fzf-tab goes right after compinit (570) and before autosuggestions (700),
        # which wraps widgets fzf-tab needs to see first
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
    fzf = {
      enable = true;
      enableZshIntegration = true;
    };
    eza = {
      enable = true;
      icons = "always";
      enableZshIntegration = true;
    };
    zoxide = {
      enable = true;
      enableZshIntegration = true;
      options = [
        "--cmd cd"
      ];
    };
    direnv = {
      enable = true;
      nix-direnv.enable = true;
    };
    starship = {
      enable = true;
      # Configuration written to ~/.config/starship.toml
      settings = {
        character = {
          success_symbol = "[🌵➜](bold green)";
          error_symbol = "[🌶️ ➜](bold red)";
        };
      };
    };
    nushell = {
      enable = true;
      # load home.sessionVariables like zsh does (26.11 default; stateVersion still means false)
      loadSessionVariables = true;
      # the external completer comes from carapace's nushell integration below; it only sets
      # one when none is set, so don't define completions.external.completer here
      settings = {
        show_banner = false;
        completions = {
          case_sensitive = false;
          quick = true; # auto-select the only completion
          partial = true; # fill in the common prefix
          algorithm = "fuzzy"; # prefix or fuzzy
          external = {
            enable = true; # also look in $env.PATH for suggestions
            max_results = 100; # lower is faster but may omit options
          };
        };
      };
    };
    # completions for nushell only; zsh uses its own completion system with fzf-tab
    carapace = {
      enable = true;
      enableZshIntegration = false;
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
