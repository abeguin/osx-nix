{ config, ... }:
let
  # Socket of the Secretive agent. Secretive keeps the keys in the Secure
  # Enclave and asks for Touch ID at each use.
  secretiveSocket = "${config.home.homeDirectory}/Library/Containers/com.maxgoedjen.Secretive.SecretAgent/Data/socket.ssh";
in
{
  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;

    # Keys and values use the upstream directive names of ssh_config(5).
    settings = {
      "*" = {
        IdentityAgent = secretiveSocket;
        AddKeysToAgent = "no";
        ForwardAgent = false;
        ServerAliveInterval = 60;
        ServerAliveCountMax = 3;
      };

      "github.com" = {
        User = "git";
      };

      "gitlab.com" = {
        User = "git";
      };

      # Old RSA keys in files. Keep them until the servers know the
      # Secretive key. UseKeychain reads the passphrase from the macOS
      # keychain. Only the ssh of macOS knows this option.
      "ssh.hesge.ch" = {
        IgnoreUnknown = "UseKeychain";
        UseKeychain = true;
        IdentityFile = "~/.ssh/old/audiotactile_rsa";
        IdentitiesOnly = true;
      };

      "vps483687.ovh.net" = {
        IgnoreUnknown = "UseKeychain";
        UseKeychain = true;
        IdentityFile = "~/.ssh/audiotactile_ovh_rsa";
        IdentitiesOnly = true;
      };
    };
  };

  # Tools that read SSH_AUTH_SOCK (ssh-add, git) also use the Secretive agent.
  home.sessionVariables.SSH_AUTH_SOCK = secretiveSocket;

  # Home Manager loads the session variables only once. A shell that inherits
  # __HM_SESS_VARS_SOURCED (for example from zellij or from the terminal)
  # keeps the launchd socket. Fish sets the variable again at each start.
  programs.fish.shellInit = ''
    set -gx SSH_AUTH_SOCK ${secretiveSocket}
  '';
}
