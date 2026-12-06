# Extra command-line tools picked from other configs (only ones you did not already have).
{ pkgs, ... }:
{
  home.packages = with pkgs; [
    # git / nix / dev
    delta
    difftastic
    gh
    just
    statix
    deadnix
    mprocs
    # files and text
    choose
    sd
    hexyl
    glow
    ouch
    rsync
    rclone
    ripgrep-all
    file
    imagemagick
    inotify-tools
    # disk and system
    dust
    dua
    gdu
    procs
    progress
    psmisc
    strace
    lurk
    # network
    gping
    doggo
    httpie
    tcpdump
    traceroute
    whois
    magic-wormhole
    # misc
    jq
    tldr
    asciinema
    eva
    lemmeknow
    try
    edir
  ];
}
