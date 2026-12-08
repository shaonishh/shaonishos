{ ... }:
{
  programs.difftastic.enable = true;
  programs.git = {
    enable = true;
    lfs.enable = true;
    signing = {
      format = "ssh";
      key = "~/.ssh/id_ed25519.pub";
      signByDefault = true;
    };
    ignores = [
      ".scratch"
      "*sync-conflict*"
    ];
    settings = {
      user.name = "shaonishh";
      user.email = "362406595+shaonishh@users.noreply.github.com";
      init.defaultBranch = "main";
      pull.rebase = true;
      rerere.enabled = true;
      column.ui = "auto";
      fetch.prune = true;
      interactive.singlekey = true;
    };
  };
}
