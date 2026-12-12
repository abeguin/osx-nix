{
  pkgs,
  hostname,
  flake_path,
  ...
}:
let
  flake = ''(builtins.getFlake "${flake_path}")'';
  darwinOptions = ''${flake}.darwinConfigurations."${hostname}".options'';
in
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

    # Language servers; run `hx --health` to see the missing ones
    extraPackages = with pkgs; [
      tinymist
      nixd
      marksman
      taplo
      yaml-language-server
      bash-language-server
      ruff
      ty
      vscode-langservers-extracted
      typescript-language-server
      fish-lsp
      dockerfile-language-server
      helm-ls
      shfmt
      ltex-ls-plus
    ];

    languages = {
      language-server = {
        # nixd completes the nix-darwin and home-manager options of this flake
        nixd = {
          command = "nixd";
          config.nixd = {
            nixpkgs.expr = "import ${flake}.inputs.nixpkgs { }";
            options = {
              nix-darwin.expr = darwinOptions;
              home-manager.expr = "${darwinOptions}.home-manager.users.type.getSubOptions [ ]";
            };
          };
        };
        tinymist = {
          command = "tinymist";
          config = {
            # exportPdf = "onSave";
            formatterMode = "typstyle";
          };
        };
        # LanguageTool: grammar and spelling for French and English prose
        ltex = {
          command = "ltex-ls-plus";
          config.ltex = {
            # "auto" detects the language of each document
            language = "auto";
            enabled = [
              "markdown"
              "typst"
            ];
          };
        };
      };
      language = [
        {
          name = "markdown";
          language-servers = [
            "marksman"
            "ltex"
          ];
        }
        {
          name = "bash";
          # shfmt reads the indentation from .editorconfig, if present
          formatter.command = "shfmt";
        }
        {
          name = "nix";
          auto-format = true;
          formatter.command = "${pkgs.nixfmt}/bin/nixfmt";
          language-servers = [
            "nixd"
            "nil"
          ];
        }
        {
          name = "typst";
          language-servers = [
            "tinymist"
            "ltex"
          ];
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
