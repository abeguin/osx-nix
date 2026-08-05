{ pkgs, ... }:
{
  programs.helix = {
    enable = true;
    defaultEditor = true;
    settings = {
      editor = {
        auto-save = true;
        auto-format = true;
      };
      theme = "flexoki_dark";
      keys = {
        normal = {
          # Raccourcis débutant par la touche Espace
          space = {
            "w" = ":w"; # Espace puis w
            "W" = ":wa"; # Espace puis W (Maj + w)
          };

          # Sauvegarde rapide avec Ctrl + s en mode normal
          "C-s" = ":w";
        };

        insert = {
          # Sauvegarde rapide depuis le mode insertion avec Ctrl + s
          "C-s" = [
            "normal_mode"
            ":w"
          ];
        };
      };
    };

    extraPackages = [ pkgs.tinymist ];

    languages = {
      language-server.tinymist = {
        command = "tinymist";
        config = {
          # exportPdf = "onSave";
          formatterMode = "typstyle";
        };
      };
      language = [
        {
          name = "nix";
          auto-format = true;
          formatter.command = "${pkgs.nixfmt}/bin/nixfmt";
          language-servers = [ "nil" ];
        }
        {
          name = "typst";
          language-servers = [ "tinymist" ];
          auto-format = true;
          formatter = {
            command = "tinymist";
            args = [
              "format"
              "-"
            ];
          };
        }
      ];

    };

  };
}
