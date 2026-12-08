{ ... }:
{
  programs.ssh = {
    enable = true;
    matchBlocks = {
      "*" = {
        # controlMaster = "auto"; # connection multiplexing
      };
      "*github.com" = {
        user = "git";
        identityFile = "~/.ssh/id_ed25519";
      };
    };
  };
}
