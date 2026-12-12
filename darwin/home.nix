{
  config,
  pkgs,
  pkgs-unstable,
  user,
  ...
}:

{
  fonts.fontconfig.enable = true;

  home = {
    packages =
      with pkgs;
      [
        claude-code
        docker
        direnv
        shellcheck
        taskwarrior3
        gh
        nil
        ruff
        yq-go
        jjui
        frogmouth
        nerd-fonts.fira-code
        #      aerc
        #      notmuch
        #      meli
        #      isync
        #      bitwarden-cli
        gh-dash
        graphviz
        plantuml
        drawio
        utm
        bws
        qemu
        kubectl
        kubernetes-helm
        k9s
        tealdeer
        ripgrep
        ouch
        television
        difftastic
        lazygit
        lazydocker
        colima
        claude-code
        glab
      ]
      ++ [ pkgs-unstable.devenv ];
    username = "${user}";
    homeDirectory = "/Users/${user}";
    stateVersion = "26.05";
  };

  programs = {
    # Better `cat`
    bat.enable = true;
    fzf.enable = true;
    jq.enable = true;
    eza.enable = true;
    fd.enable = true;
    # Replaces the fish plugin "z"; keeps the `z` command and adds `zi`
    zoxide.enable = true;
    jujutsu.enable = true;
    # Install btop https://github.com/aristocratos/btop
    btop.enable = true;
    home-manager.enable = true;
    fastfetch.enable = true;
    mergiraf.enable = true;
    awscli.enable = true;
    man = {
      enable = true;
      package = pkgs.man;
    };
  };
}
