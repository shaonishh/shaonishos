{ pkgs, ... }:

{
  environment.variables = {
    EDITOR = "hx";
    VISUAL = "hx";
  };

  programs = {
    firefox.enable = true;
    nix-ld.enable = true;
    nh = {
      enable = true;
      flake = "/etc/nixos";
    };
    seahorse.enable = true;
    fuse.userAllowOther = true;
    mtr.enable = true;
    gnupg.agent = {
      enable = true;
      enableSSHSupport = true;
    };
  };

  environment.systemPackages = with pkgs; [

    # --- Noctalia helpers ---
    matugen # colour palette generator
    gpu-screen-recorder # screen recording
    power-profiles-daemon # power profile switching
    upower # battery info

    # --- Nix tools ---
    alejandra # Nix formatter
    nixfmt # Nix formatter
    nil # Nix language server
    nixd # Nix language server
    nixdoc # Nix docs generator

    # --- System info and hardware ---
    hwinfo # hardware probe
    pciutils # lspci, setpci
    usbutils # USB tools
    lshw # detailed hardware info
    lm_sensors # hardware temperatures
    inxi # system information
    mesa-demos # needed by inxi
    dysk # disk space, nicely formatted
    duf # disk usage viewer
    ncdu # disk usage analyzer
    onefetch # repo / system info
    v4l-utils # camera tools (OBS virtual camera)

    # --- Terminal tools ---
    killall # kill processes by name
    libnotify # notify-send
    brightnessctl # screen brightness
    timer # sleep with a progress bar
    numbat # scientific calculator
    eza # ls replacement
    fd # find replacement
    ripgrep # grep replacement
    mdcat # markdown in the terminal
    cowsay
    lolcat
    cmatrix
    socat
    wget
    unzip
    unrar
    sqlite
    gnumake
    pkg-config
    python3
    isd # systemd explorer
    netscanner # find devices on the network
    cointop # crypto prices
    ytmdl # download audio from YouTube
    translate-shell

    # --- System monitors ---
    htop
    ttop
    zenith
    bottom
    gotop

    # --- Desktop apps ---
    mpv
    file-roller # archive manager
    pavucontrol # audio levels and devices
    playerctl # media keys for scripts
    cliphist # clipboard history
    ffmpeg
  ];
}
