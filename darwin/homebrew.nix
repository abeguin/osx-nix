{
  homebrew = {
    enable = true;

    onActivation = {
      autoUpdate = true;
      upgrade = true;
      cleanup = "zap";
      extraFlags = [
        "--verbose"
        "--force-cleanup"
      ];
    };

    global = {
      autoUpdate = true;
      brewfile = true;
    };

    # https://github.com/mas-cli/mas
    masApps = {
      # "Microsoft Excel" = 462058435;
      # "Microsoft PowerPoint" = 462062816;
      "Xcode" = 497799835;
    };

    # taps
    taps = [ ];

    # cellar apps
    brews = [
      "opencode"
      "mas"
      "bitwarden-cli"
      "structurizr-cli"
      "helm"
      "nono"
      "docker-credential-helper"
    ];

    # cask apps
    casks = [
      "telegram-desktop"
      "vlc"
      "kitty"
      "firefox"
      "logitech-g-hub"
      "intellij-idea"
      "arc"
      "bitwarden"
      "nextcloud"
      "keepassxc"
      "microsoft-excel"
      "microsoft-word"
      "microsoft-powerpoint"
      "signal"
      #      "android-studio"
      "google-chrome"
      "obsidian"
      "tabby"
      "lens"
      "visual-studio-code"
      "webstorm"
      "pycharm"
      "zen"
      "phpstorm"
      "figma"
    ];

  };

}
