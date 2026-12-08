{ inputs, pkgs, username, ... }:
{
  imports = [ inputs.sops-nix.nixosModules.sops ];
  environment.systemPackages = [ pkgs.sops ];

  sops = {
    useSystemdActivation = true;
    age.keyFile = "/var/lib/sops/age/keys.txt";
    defaultSopsFile = ../../.secrets/shaonishos.yaml;
    secrets = {
      cachix_key.owner = username;
      github_access_token.owner = username;
    };
  };
}
