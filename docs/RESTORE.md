# shaonishos: backup, restore and daily routine

## Daily routine
    cd /etc/nixos
    git add -A                       # flakes ignore files git does not know about
    sudo nixos-rebuild switch --flake /etc/nixos#shaonishos
    git commit -m "what changed"
    git push
    tools/deploy-neocities.sh        # optional: refresh the Neocities mirror

Roll back a bad rebuild: `sudo nixos-rebuild switch --rollback`, or pick an older generation in the boot menu.
Update inputs now and then: `nix flake update`, rebuild, commit `flake.lock`.

## What the GitHub repo already backs up
Everything git tracks: flake.nix, flake.lock, home/, hosts/, lib/, modules/, site-src/, tools/, docs/.

## What it does NOT back up
- ~/.ssh/id_ed25519 (private key). Do not copy it around; make a new key per machine.
- Your SSH passphrase and GitHub 2FA recovery codes: keep them offline.
- ~/.config/neocities/api_key: recreate from the Neocities dashboard.
- Personal files (Documents, Pictures, downloads, browser profile).
- hosts/shaonishos/hardware-configuration.nix IS tracked but belongs to this PC; regenerate it on other hardware.

## New machine
1. Install NixOS normally and log in.
2. Get git temporarily: `nix-shell -p git`
3. Clone over HTTPS (public repo, no key needed):
       sudo mv /etc/nixos /etc/nixos.orig
       sudo git clone https://github.com/shaonishh/shaonishos.git /etc/nixos
       sudo chown -R "$USER": /etc/nixos
4. Regenerate hardware settings for THIS machine:
       cd /etc/nixos
       sudo nixos-generate-config --show-hardware-config | tee hosts/shaonishos/hardware-configuration.nix
5. Check the host config fits the new hardware: the Intel graphics module, UEFI systemd-boot, and the user name in flake.nix.
6. Build:
       git add -A
       sudo nixos-rebuild switch --flake /etc/nixos#shaonishos
7. Your git name and email come back automatically (home/git.nix).
8. SSH on the new machine: make a NEW key (do not reuse the old one):
       ssh-keygen -t ed25519 -a 100 -C "shaonishh" -f ~/.ssh/id_ed25519
       cat ~/.ssh/id_ed25519.pub
   Add that .pub line in GitHub > Settings > SSH and GPG keys, then:
       ssh -T git@github.com
       git -C /etc/nixos remote set-url origin git@github.com:shaonishh/shaonishos.git
   One key per machine means a lost laptop costs you one revoked key, not all of them.
