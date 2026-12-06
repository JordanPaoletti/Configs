{ pkgs, ... }:
{
  imports = [
    ../../modules/desktop/cli
    ../../modules/opts
  ];

  home = {
    username = "jordan";
    homeDirectory = "/home/jordan";
    flakePath = "/home/jordan/.config/home-manager";
  };

  # https://nixos.wiki/wiki/FAQ/When_do_I_update_stateVersion
  home.stateVersion = "23.05";

  home.sessionVariables = { };

  # Nicely reload system units when changing configs
  systemd.user.startServices = "sd-switch";

  # Let Home Manager install and manage itself.
  programs.home-manager.enable = true;

  # optional modules
  myAi.enable = true;

  # Setup Direnv
  programs.direnv = {
    enable = true;
    enableZshIntegration = true;
    nix-direnv.enable = true;
  };

}
