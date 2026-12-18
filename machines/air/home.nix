{ config, pkgs, ... }:

{
  imports = [
    ../../modules/desktop/cli
    ../../modules/lib
    ../../modules/opts
  ];

  # Home Manager needs a bit of information about you and the paths it should
  # manage.
  home = {
    username = "jordan";
    homeDirectory = "/Users/jordan";
    flakePath = "/Users/jordan/.config/home-manager";
  };

  programs.zsh = {
    shellAliases = {
      nds = "sudo darwin-rebuild switch --flake ~/.config/home-manager";
    };
    envExtra = ''
      export PATH="/Users/$USER/.local/bin:$PATH"
      export PATH="/Users/$USER/.toolbox/bin:$PATH"
      export PATH="/Users/$USER/dev/scripts/shell:$PATH"
      export PATH="/opt/homebrew/bin:$PATH"
      export PATH="$HOME/.cargo/bin:$PATH"
    '';

    initContent = ''
      # eval $(brew shellenv)

      # stop mac updates from breaking nix
      if [ -e '/nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh' ]; then
        . '/nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh'
      fi

    '';

  };

  home.packages = with pkgs; [
    # system
    nerd-fonts.jetbrains-mono

    # programming
    rustc
    cargo
    clippy
    rustfmt
    rust-analyzer
    cargo-watch
    cargo-edit
    cargo-deny
  ];

  # rust-analyzer needs the std source, which nixpkgs ships separately
  home.sessionVariables.RUST_SRC_PATH = "${pkgs.rustPlatform.rustLibSrc}";

  # Per-project dev shells (see dev-flakes/rust.nix): `echo "use flake" > .envrc`
  programs.direnv = {
    enable = true;
    enableZshIntegration = true;
    nix-direnv.enable = true;
  };

  # Optional Modules
  myAi.enable = true;

  # https://nixos.wiki/wiki/FAQ/When_do_I_update_stateVersion
  home.stateVersion = "25.05";

  # Let Home Manager install and manage itself.
  programs.home-manager.enable = true;

  home.file = {
    ".hammerspoon/init.lua".source =
      config.lib.file.mkFlakeSymlink ../../dotfiles/.hammerspoon-init.lua;
  };

}
