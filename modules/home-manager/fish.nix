{ pkgs, config, ... }:
{
  programs.fish = {
    enable = true;
    shellInitLast = ''
      /opt/homebrew/bin/brew shellenv fish | source
    '';
    interactiveShellInit = ''
      set fish_greeting # Disable greeting
    '';
    plugins = [
      {
        name = "fish-you-should-use";
        src = pkgs.fishPlugins.fish-you-should-use.src;
      }
      {
        name = "git-abbr";
        src = pkgs.fishPlugins.git-abbr.src;
      }
      {
        name = "fzf";
        src = pkgs.fishPlugins.fzf-fish.src;
      }
    ];
    shellAbbrs = {
      cat = "bat";
      grep = "rg";
      find = "fd";
      # nono already isolates Claude Code. The Claude Code sandbox cannot
      # start inside the nono sandbox, so the abbreviation turns it off.
      claude = "nono run --profile claude-secrets -- claude --settings '{\"sandbox\":{\"enabled\":false}}'";
    };
    functions = {
      fish_vcs_prompt = ''
        # If a prompt succeeded, we assume that it's printed the correct info.
        # This is so we don't try svn if git already worked.
        fish_jj_prompt $argv
        or fish_git_prompt $argv
        # or fish_hg_prompt $argv
        # The svn and fossil prompts are disabled by default because they can be quite slow.
        # To enable them uncomment them.
        # You can also only use them in specific directories by checking $PWD.
        # or fish_fossil_prompt $argv
        # or fish_svn_prompt
      '';
      fish_jj_prompt = ''
        if not command -sq jj
            return 1
        end
        # jj prints @ first, then the closest ancestor with a local bookmark
        # (only when @ has no bookmark of its own).
        set -l lines (
            jj log 2>/dev/null --no-graph --ignore-working-copy --color=always \
                --revisions '@ | heads(::@ & bookmarks())' \
                --template '
                    if(current_working_copy,
                        separate(" ",
                            label("bookmark", local_bookmarks.map(|b| b.name()).join(" ")),
                            change_id.shortest(6),
                            coalesce(
                                description.first_line(),
                                if(empty,
                                    label("parent_desc",
                                        parents.filter(|p| p.description())
                                            .map(|p| "↳ " ++ p.description().first_line())
                                            .join(", "))),
                                label("empty_desc", "(no desc)"),
                            ),
                            if(empty, label("empty", "(empty)")),
                            if(conflict, label("conflict", "×")),
                            if(divergent, label("divergent", "!")),
                        ),
                        label("bookmark", local_bookmarks.map(|b| b.name()).join(" ")),
                    ) ++ "\n"
                '
        )
        or return 1
        test -n "$lines[1]"; or return 1
        # Put the closest bookmark before the information on @.
        printf ' (%s)' (string join ' ' $lines[2] $lines[1])
      '';
    };
  };

  # Fish loads this file only on the first completion of `nono`.
  # nono comes from Homebrew, so the script asks the binary for its completions at run time.
  xdg.configFile."fish/completions/nono.fish".text = ''
    if command -q nono
        nono completion fish | source
    end
  '';

  # Completions of `tv` (television). Fish reads only the first tv.fish that
  # it finds, so this file loads the completions of the package (options and
  # subcommands), then adds the channel names. The shell integration of
  # television stays off: it binds Ctrl+T and Ctrl+R, which fzf.fish uses.
  xdg.configFile."fish/completions/tv.fish".text = ''
    source ${config.programs.television.package}/share/fish/vendor_completions.d/tv.fish
    complete -c tv -n __fish_tv_needs_command -f -a "(tv list-channels 2>/dev/null)" -d Channel
  '';
}
