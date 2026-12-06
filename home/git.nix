# Git identity (GitHub noreply address) plus useful settings picked from other configs.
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
      push = {
        default = "current";
        autoSetupRemote = true;
      };
      fetch.prune = true;
      rerere.enabled = true;
      column.ui = "auto";
      interactive.singlekey = true;
      alias = {
        ff = "merge --ff-only";
        lg = "log --color --graph --pretty=format:'%Cred%h%Creset -%C(yellow)%d%Creset %s %Cgreen(%cr) %C(bold blue)<%an>%Creset' --abbrev-commit";
        graph = "log --decorate --oneline --graph";
        pushall = "!git remote | xargs -L1 git push --all";
      };
    };
    ignores = [
      ".direnv"
      "result"
      "result-*"
      ".scratch"
      "*sync-conflict*"
    ];
  };
}
