{ config, pkgs, ... }:
{
  programs.zsh = {
    enable = true;

    syntaxHighlighting = {
      enable = true;
    };

    dotDir = "${config.xdg.configHome}/zsh";

    initContent = ''
      bindkey -M viins 'jk' vi-cmd-mode
      bindkey -M viins '^K' kill-line

      if command -v luarocks &> /dev/null; then
        eval "$(luarocks path --bin)"
      fi

      # sesh tmux fzf integration
      function sesh-sessions() {
        {
          exec </dev/tty
          exec <&1
          local session
          session=$(sesh list -t -c | fzf --height 40% --reverse --border-label ' sesh ' --border --prompt '⚡  ')
          zle reset-prompt > /dev/null 2>&1 || true
          [[ -z "$session" ]] && return
          sesh connect $session
        }
      }

      zle     -N             sesh-sessions
      bindkey -M emacs '\es' sesh-sessions
      bindkey -M vicmd '\es' sesh-sessions
      bindkey -M viins '\es' sesh-sessions

      # jump to any tmux window across sessions (attaches when outside tmux)
      function tmux-windows() {
        {
          exec </dev/tty
          exec <&1
          tmux-window-picker
          zle reset-prompt > /dev/null 2>&1 || true
        }
      }

      zle     -N             tmux-windows
      bindkey -M emacs '\ew' tmux-windows
      bindkey -M vicmd '\ew' tmux-windows
      bindkey -M viins '\ew' tmux-windows

      # Rebind fzf cd widget from ALT-C to CTRL-F
      bindkey -r '\ec'
      bindkey '^F' fzf-cd-widget

      # easily invoke a shell with a package from nixpkgs
      function nshell () { nix shell nixpkgs#$1 }

      for f in ${config.xdg.configHome}/zsh/functions/*.zsh(N); do
        source "$f"
      done
    '';

    envExtra = ''
      export PATH="/home/$USER/.deno/bin:$PATH"
      export PATH="/home/$USER/.local/bin:$PATH"
    '';

    sessionVariables = {
      PATH = "/home/$USER/.deno/bin:$PATH";
    };

    oh-my-zsh = {
      enable = true;
      plugins = [
        "git"
        "vi-mode"
        "kubectl"
      ];
    };

    history.share = false;

    shellAliases = {
      hms = "home-manager --flake . switch";
      "nixfmt." = "nixfmt $(find . -name '*.nix')";
      sudoe = "sudo --preserve-env=PATH env";
      nixd = "nix develop -c $SHELL";
    };
  };

  programs.fzf = {
    enable = true;
    enableZshIntegration = true;
    defaultOptions = [
      "--ansi"
      # https://github.com/catppuccin/fzf
      "--color=bg+:#313244,bg:#1e1e2e,spinner:#f5e0dc,hl:#f38ba8"
      "--color=fg:#cdd6f4,header:#f38ba8,info:#cba6f7,pointer:#f5e0dc"
      "--color=marker:#f5e0dc,fg+:#cdd6f4,prompt:#cba6f7,hl+:#f38ba8"
    ];
  };

  programs.zoxide = {
    enable = true;
    enableZshIntegration = true;
  };

  programs.starship = {
    enable = true;
    enableZshIntegration = true;

    settings = {
      #      format = "$all$directory$character";
    };
  };

  xdg.configFile."zsh/functions".source = config.lib.file.mkFlakeSymlink ./functions;
}
