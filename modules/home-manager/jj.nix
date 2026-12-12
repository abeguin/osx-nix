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

  programs.fish = {
    shellAbbrs = {
      jjla = "jj log -r 'all()' -n 15";
    };
  };
}
