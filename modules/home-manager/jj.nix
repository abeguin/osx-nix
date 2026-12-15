{ git_name, git_email, ... }:
{

  programs.jujutsu = {
    enable = true;
    settings = {
      user = {
        name = "${git_name}";
        email = "${git_email}";
      };
      ui = {
        paginate = "never";
        diff-formatter = [
          "difft"
          "--color=always"
          "$left"
          "$right"
        ];
        merge-editor = "mergiraf";
        # jj log and jj show mark the signed commits. jj runs ssh-keygen to
        # verify each signature, so these commands are a little slower.
        show-cryptographic-signatures = true;
      };
      colors = {
        # Description of the parent in the fish prompt when @ is empty.
        parent_desc = "bright black";
      };
      templates = {
        git_push_bookmark = "'afo/push-' ++ change_id.short()";
      };
      fix = {
        tools = {
          # jj fix sends the file on stdin and reads the result on stdout
          ruff = {
            command = [
              "ruff"
              "format"
              "--stdin-filename=$path"
              "-"
            ];
            patterns = [ "glob:'**/*.py'" ];
          };
        };
      };
    };
  };

  # Personal Claude Code skill for jj, available in all projects
  home.file.".claude/skills/jj-vcs".source = ./claude-skills/jj-vcs;

  programs.fish = {
    shellAbbrs = {
      jjla = "jj log -r 'all()' -n 15";
    };
  };
}
