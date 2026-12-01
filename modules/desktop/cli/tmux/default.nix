{
  config,
  lib,
  pkgs,
  ...
}:
let
  tmux-window-picker = pkgs.writeShellApplication {
    name = "tmux-window-picker";
    runtimeInputs = [
      config.programs.tmux.package
      config.programs.fzf.package
      pkgs.coreutils
      pkgs.gawk
    ];
    text = builtins.readFile ./window-picker.sh;
  };
  tmux-last-window = pkgs.writeShellApplication {
    name = "tmux-last-window";
    runtimeInputs = [ config.programs.tmux.package ];
    text = builtins.readFile ./last-window.sh;
  };
in
{
  home.packages = [
    tmux-window-picker
    tmux-last-window
  ];

  xdg.configFile."tmux/user.conf".source =
    config.lib.file.mkFlakeSymlink ../../../../dotfiles/.tmux.conf;

  programs.tmux = {
    enable = true;
    extraConfig = ''
      unbind r
      bind-key r source-file ${config.xdg.configHome}/tmux/tmux.conf \; display-message "tmux.conf reloaded"

      source-file ${config.xdg.configHome}/tmux/user.conf


      set -g default-terminal "tmux-256color"
      set -g @catppuccin_flavor "mocha"
      set -g @catppuccin_window_status_style "rounded"
      set -g @catppuccin_window_default_text "#W"
      set -g @catppuccin_window_current_text "#W"
      set -g @catppuccin_window_text "#W"
      set-window-option -g automatic-rename off

      set -g @catppuccin_window_left_separator ""
      set -g @catppuccin_window_right_separator " "
      set -g @catppuccin_window_middle_separator " █"
      set -g @catppuccin_window_number_position "right"

      set -g @catppuccin_window_default_fill "number"

      set -g @catppuccin_window_current_fill "number"

      set -g @catppuccin_status_modules_right "directory user host session"
      set -g @catppuccin_status_left_separator  " "
      set -g @catppuccin_status_right_separator ""
      set -g @catppuccin_status_fill "icon"
      set -g @catppuccin_status_connect_separator "no"

      set -g @catppuccin_directory_text "#{pane_current_path}"

      # sesh integration
      bind-key t run-shell "sesh connect \"$(
        sesh list --icons | fzf-tmux -p 80%,70% \
          --no-sort --ansi --border-label ' sesh ' --prompt '⚡  ' \
          --header '  ^a all ^t tmux ^g configs ^x zoxide ^d tmux kill ^f find' \
          --bind 'tab:down,btab:up' \
          --bind 'ctrl-a:change-prompt(⚡  )+reload(sesh list --icons)' \
          --bind 'ctrl-t:change-prompt(🪟  )+reload(sesh list -t --icons)' \
          --bind 'ctrl-g:change-prompt(⚙️  )+reload(sesh list -c --icons)' \
          --bind 'ctrl-x:change-prompt(📁  )+reload(sesh list -z --icons)' \
          --bind 'ctrl-f:change-prompt(🔎  )+reload(fd -H -d 2 -t d -E .Trash . ~)' \
          --bind 'ctrl-d:execute(tmux kill-session -t {2..})+change-prompt(⚡  )+reload(sesh list --icons)' \
          --preview-window 'right:55%' \
          --preview 'sesh preview {}'
      )\""

      bind-key f run-shell -b "${lib.getExe tmux-window-picker}"

      run-shell "${lib.getExe tmux-last-window} init"
      bind-key p run-shell "${lib.getExe tmux-last-window}"

      set -g detach-on-destroy off # don't exit from tmux when closing a session

      run-shell ${pkgs.tmuxPlugins.catppuccin}/share/tmux-plugins/catppuccin/catppuccin.tmux

      set -g window-status-current-style default
    '';

    plugins = with pkgs.tmuxPlugins; [
      yank
      catppuccin
    ];
  };
}
