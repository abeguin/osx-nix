{ config, git_email, ... }:
let
  # Public key of the Secretive secret. The private key stays in the Secure
  # Enclave. Each signature asks for Touch ID.
  signingKey = "ecdsa-sha2-nistp384 AAAAE2VjZHNhLXNoYTItbmlzdHAzODQAAAAIbmlzdHAzODQAAABhBIWShzFDjlW8ClGU3Bw4d77AVws20mFvzimnBhuec+vsZvjzQ+/iOYjFy40qUBGWmYfmnIndFg0IG7nnEVoQIXtcAtaVWFNUxG3tV9CvZ2EomjOlE/F/w7lDIg3/XDA5tA==";

  # Git and jj read this file to verify the signatures.
  allowedSigners = "${config.xdg.configHome}/git/allowed_signers";
in
{
  xdg.configFile."git/allowed_signers".text = ''
    ${git_email} namespaces="git" ${signingKey}
  '';

  # Git signs each commit and each tag.
  programs.git.settings = {
    gpg.format = "ssh";
    gpg.ssh.allowedSignersFile = allowedSigners;
    user.signingKey = "key::${signingKey}";
    commit.gpgSign = true;
    tag.gpgSign = true;
  };

  # jj rewrites commits often. It signs them only at push time, so Touch ID
  # asks once per push and not at each rewrite.
  programs.jujutsu.settings = {
    signing = {
      behavior = "drop";
      backend = "ssh";
      key = signingKey;
      backends.ssh.allowed-signers = allowedSigners;
    };
    # At push time, jj signs my own commits that have no signature.
    revsets.git-sign-on-push = "~signed() & mine()";
  };
}
