{ pkgs, ... }:
{
  programs.git = {
    enable = true;
    package = pkgs.gitFull;
    settings = {
      alias = {
        ff = "merge --ff-only";
        fast-forward = "merge --ff-only";
        pushall = "!git remote | xargs -L1 git push --all";
        lg = "log --color --graph --pretty=format:'%Cred%h%Creset -%C(yellow)%d%Creset %s %Cgreen(%cr) %C(bold blue)<%an>%Creset' --abbrev-commit";
        graph = "log --decorate --oneline --graph";
        add-nowhitespace = "!git diff -U0 -w --no-color | git apply --cached --ignore-whitespace --unidiff-zero -";
      };
      user.name = "shaonishh";
      user.email = "362406595+shaonishh@users.noreply.github.com";
      core.editor = "${pkgs.vim}/bin/vim";
      commit.gpgsign = true;
      push = {
        default = "current";
        autoSetupRemote = true;
      };
    };
    lfs.enable = true;
    ignores = [
      ".direnv"
      "result"
    ];
  };
}
