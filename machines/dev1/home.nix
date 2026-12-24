{ config, pkgs, ... }:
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

  home.sessionVariables = {
    # Docker API clients use the rootless podman socket
    DOCKER_HOST = "unix://$XDG_RUNTIME_DIR/podman/podman.sock";
  };

  # Machine-local helper scripts. Points at the live checkout (not the store)
  # so edits to scripts take effect without a rebuild.
  home.sessionPath = [ "${config.home.flakePath}/machines/dev1/shell" ];

  # Nicely reload system units when changing configs
  systemd.user.startServices = "sd-switch";

  # Let Home Manager install and manage itself.
  programs.home-manager.enable = true;

  # optional modules
  myAi.enable = true;

  # SSH client: use the non-default-named github key and load keys into
  # the system ssh-agent (programs.ssh.startAgent) on first use.
  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
    settings = {
      "*" = {
        AddKeysToAgent = "yes";
      };
      "github.com" = {
        IdentityFile = "~/.ssh/gh";
        IdentitiesOnly = true;
      };
    };
  };

  # Setup Direnv
  programs.direnv = {
    enable = true;
    enableZshIntegration = true;
    nix-direnv.enable = true;
  };

}
