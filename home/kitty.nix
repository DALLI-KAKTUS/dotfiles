_: {
  programs.kitty = {
    enable = true;
    themeFile = "Catppuccin-Mocha";
    font.name = "VictorMono Nerd Font Mono";
    font.size = 14;
    shellIntegration.enableZshIntegration = true;
    settings = {
      active_tab_background = "#fab387"; # peach instead of the theme's mauve
      macos_option_as_alt = true;
      macos_titlebar_color = "background";
      tab_bar_min_tabs = 2;
      tab_bar_edge = "top";
      tab_bar_style = "powerline";
      tab_powerline_style = "slanted";
      tab_title_template = "{title}{' :{}:'.format(num_windows) if num_windows > 1 else ''}";
      cursor_shape = "block";
      cursor_blink_interval = -1;
      cursor_stop_blinking_after = 15;
      strip_trailing_spaces = "smart";
      url_prefixes = "http https";
      url_style = "curly";
      background_opacity = "1";
    };
  };
}
