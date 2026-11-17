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
        tig
        gh
        nil
        jq
        yq-go
        jjui
        frogmouth
        yazi
        zellij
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
        k9s
        tealdeer
        ripgrep
        broot
        ouch
        fd
        television
        difftastic
        graphviz
        lazygit
        lazyjj
        lazydocker
        lazycli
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
