{ pkgs, username, ... }:
{
  networking.hostName = "shaonishos";

  boot.kernelPackages = pkgs.linuxPackages_latest;

  system.nixos.distroName = "shaonishos";
  system.nixos.distroId = "shaonishos";
  system.nixos.vendorName = "shaonishos";
  system.nixos.vendorId = "shaonishos";

  time.timeZone = "Asia/Dhaka";
  services.timesyncd.enable = true;

  i18n = {
    defaultLocale = "en_US.UTF-8";
    supportedLocales = [ "en_US.UTF-8/UTF-8" ];
    extraLocaleSettings = {
      LC_ADDRESS = "en_US.UTF-8";
      LC_IDENTIFICATION = "en_US.UTF-8";
      LC_MEASUREMENT = "en_US.UTF-8";
      LC_MONETARY = "en_US.UTF-8";
      LC_NAME = "en_US.UTF-8";
      LC_NUMERIC = "en_US.UTF-8";
      LC_PAPER = "en_US.UTF-8";
      LC_TELEPHONE = "en_US.UTF-8";
      LC_TIME = "en_US.UTF-8";
    };
  };

  console = {
    font = "Lat2-Terminus16";
    keyMap = "us";
  };

  users.mutableUsers = true;
  users.users.${username} = {
    isNormalUser = true;
    description = "shaonishos";
    home = "/home/${username}";
    shell = pkgs.zsh;
    extraGroups = [
      "wheel"
      "networkmanager"
      "audio"
      "video"
      "input"
      "storage"
      "lp"
      "i2c"
      "wireshark"
    ];
  };

  programs.zsh.enable = true;

  programs.wireshark = {
    enable = true;
    package = pkgs.wireshark;
  };

  services.smartd.enable = true;

  security.sudo = {
    enable = true;
    wheelNeedsPassword = true;
    extraConfig = ''
      Defaults timestamp_timeout=15
      Defaults pwfeedback
    '';
  };

  services.journald.settings.Journal = {
    SystemMaxUse = "100M";
    SystemKeepFree = "500M";
    RuntimeMaxUse = "32M";
    MaxRetentionSec = "7day";
  };

  #  services.journald.extraConfig = ''
  #    SystemMaxUse=100M
  #    SystemKeepFree=500M
  #    RuntimeMaxUse=32M
  #    MaxRetentionSec=7day
  #  '';

  documentation = {
    enable = true;
    man.enable = true;
    doc.enable = false;
    info.enable = false;
    nixos.enable = false;
  };

  services.printing.enable = false;
  services.avahi.enable = false;
  services.xserver.enable = false;

  fonts = {
    enableDefaultPackages = false;
    fontDir.enable = true;
    packages = with pkgs; [
      iosevka
    ];
    fontconfig = {
      enable = true;
      antialias = true;
      hinting = {
        enable = true;
        style = "slight";
      };
      subpixel = {
        rgba = "rgb";
        lcdfilter = "default";
      };
    };
  };

  environment.systemPackages = with pkgs; [
    git
    curl
    vulkan-tools
    ladybird
    mediainfo-gui
    kdePackages.kinfocenter
    kdePackages.marble
    kdePackages.kgeography
    zip
    p7zip
    xz
    zstd
    file
    gnome-disk-utility
    which
    tree
    jq
    dmidecode
    smartmontools
    nvme-cli
    ethtool
    iw
    libva-utils
    intel-gpu-tools
    ddcutil
    powertop
    keepassxc
    alacritty
    librewolf-bin
    yazi
    nautilus
    gvfs
  ];
}
