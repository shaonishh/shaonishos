{ ... }:
{
  programs.git = {
    enable = true;
    settings = {
      user = {
        name = "shaonishh";
        email = "362406595+shaonishh@users.noreply.github.com";
      };
      init.defaultBranch = "main";
      pull.rebase = true;
    };
  };
}
