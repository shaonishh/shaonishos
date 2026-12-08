
1.




{
  inputs,
  self,
  ...
}: {
  imports = [
    inputs.sops-nix.nixosModules.sops
  ];

  sops = {
    defaultSopsFile = "${self}/secrets/default.yaml";
    age.sshKeyPaths = ["/etc/ssh/ssh_host_ed25519_key"];
  };
}







2.





{ inputs, ... }:
{
  imports = [ inputs.sops.nixosModules.sops ];

  sops = {
    # do muh stuff
    age.keyFile = "/var/lib/sops-nix/key.txt";

    # don't load extra keys
    gnupg.sshKeyPaths = [ ];
  };
}





3.




{
  config,
  inputs,
  self,
  ...
}: {
  imports = [
    inputs.sops-nix.homeManagerModules.sops
  ];

  sops = {
    defaultSopsFile = "${self}/secrets/default.yaml";
    age.sshKeyPaths = [
      "${config.home.homeDirectory}/.ssh/id_ed25519"
    ];
  };
}



4.


{
  config,
  inputs,
  self,
  ...
}: {
  imports = [
    inputs.sops-nix.homeManagerModules.sops
  ];

  sops = {
    defaultSopsFile = "${self}/secrets/default.yaml";
    age.sshKeyPaths = [
      "${config.home.homeDirectory}/.ssh/id_ed25519"
    ];
  };
}
