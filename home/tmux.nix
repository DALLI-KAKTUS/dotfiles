{pkgs-unstable, ...}: {
  programs.tmux = {
    enable = true;
    terminal = "tmux-256color"; # has italics; true colour comes from kitty's RGB below
    shortcut = "a";
    keyMode = "vi";
    baseIndex = 1;
    mouse = true;
    focusEvents = true; # lets nvim's autoread notice changed files
    historyLimit = 10000;
    plugins = with pkgs-unstable.tmuxPlugins; [
      vim-tmux-navigator # C-h/j/k/l/C-\ move between tmux panes and nvim splits
      {
        plugin = catppuccin;
        extraConfig = ''
          set -g @catppuccin_flavor 'mocha'
          set -g @catppuccin_date_time_text " %a %l:%M:%S %p %Y-%m-%d"
        '';
      }
    ];
    # key bindings have no home-manager option
    extraConfig = ''
      set -as terminal-features ",xterm-kitty:RGB"

      # prefix y: searchable list of the non-default key bindings
      bind-key y display-popup -w 100% -h 70% -E 'comm -23 <(tmux list-keys | sort) <(tmux -L test -f /dev/null list-keys | sort) | cut -c-"$(tput cols)" | fzf -e -i --prompt="tmux hotkeys: " --info=inline --layout=reverse --scroll-off=5 --tiebreak=index --header "prefix=yes-prefix root=no-prefix" > /dev/null'

      unbind-key C-a
      bind-key C-a send-prefix

      bind-key : command-prompt
      bind-key r refresh-client
      bind-key L clear-history

      # windows and layouts
      bind-key space next-window
      bind-key bspace previous-window
      bind-key enter next-layout
      bind-key c new-window -c "#{pane_current_path}"
      bind-key t next-window
      bind-key T previous-window
      bind-key + select-layout main-horizontal
      bind-key = select-layout main-vertical
      bind-key C-o rotate-window

      # vim-like splits and panes; new panes open in the current directory
      bind-key v split-window -h -c "#{pane_current_path}"
      bind-key s split-window -v -c "#{pane_current_path}"
      bind-key h select-pane -L
      bind-key j select-pane -D
      bind-key k select-pane -U
      bind-key l select-pane -R
      bind-key a last-pane
      bind-key q display-panes
      bind C-l send-keys 'C-l' # prefix C-l clears the screen

      set-window-option -g other-pane-height 25
      set-window-option -g other-pane-width 80
      set-option -g display-panes-time 1500

      # copy mode: v selects, y / Enter / mouse drag copy to the macOS clipboard
      bind-key [ copy-mode
      bind-key ] paste-buffer
      bind-key -T copy-mode-vi v send -X begin-selection
      bind-key -T copy-mode-vi y send -X copy-pipe-and-cancel "pbcopy"
      unbind -T copy-mode-vi Enter
      bind-key -T copy-mode-vi Enter send -X copy-pipe-and-cancel "pbcopy"
      bind-key -T copy-mode-vi MouseDragEnd1Pane send -X copy-pipe-and-cancel "pbcopy"

      # status bar drawn by catppuccin: host on the left, clock on the right
      set-option -g status-interval 1
      set -g status-left "#{E:@catppuccin_status_host}"
      set -g status-right "#{E:@catppuccin_status_date_time}"

      setw -g monitor-activity on
      set -g visual-activity on

      # arrow keys work right after switching windows
      set-option -g repeat-time 0
    '';
  };
}
