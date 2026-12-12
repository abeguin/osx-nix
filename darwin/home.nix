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
        difftastic
        # Nix linters
        statix
        deadnix
        # General tools
        uv
        # Recent Python for uv and uvx, instead of the Python 3.9 from Xcode
        python3
        typst
        xh
        dua
        sd
        # Interactive find and replace across a project
        scooter
        lazygit
        lazydocker
        # Explore the layers of a Docker image
        dive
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
    # Fuzzy finder; the fish integration stays off to keep the
    # Ctrl+T and Ctrl+R shortcuts of fzf.fish
    television = {
      enable = true;
      enableFishIntegration = false;
    };
    # Search nixpkgs, home-manager and nix-darwin: `tv nix-search-tv`
    nix-search-tv.enable = true;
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
