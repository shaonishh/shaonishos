# /data on the 256 GB SATA SSD (sda1), plus Jellyfin, Sonarr, Radarr and qBittorrent.
# The services are reachable only from this PC (firewall stays closed).
{ lib, pkgs, username, ... }:
let
  # Each of these must not start unless /data is really mounted.
  needsData = { unitConfig.RequiresMountsFor = "/data"; };
  groupWritable = { serviceConfig.UMask = lib.mkForce "0002"; };
in
{
  fileSystems."/data" = {
    device = "/dev/disk/by-uuid/28c02803-2d72-4ff1-b8e9-065e43b57da9";
    fsType = "ext4";
    options = [ "noatime" "nofail" ];
  };

  users.groups.media = { };
  users.users.${username}.extraGroups = [ "media" ];
  users.users.jellyfin.extraGroups = [ "media" ];

  # Downloads and library live on the same disk so Sonarr/Radarr can hardlink instead of copy.
  systemd.tmpfiles.rules = [
    "d /data 0775 root media -"
    "d /data/media 2775 ${username} media -"
    "d /data/media/movies 2775 ${username} media -"
    "d /data/media/tv 2775 ${username} media -"
    "d /data/torrents 2775 qbittorrent media -"
    "d /data/torrents/movies 2775 qbittorrent media -"
    "d /data/torrents/tv 2775 qbittorrent media -"
  ];

  services.jellyfin.enable = true;

  services.sonarr = {
    enable = true;
    group = "media";
  };

  services.radarr = {
    enable = true;
    group = "media";
  };

  services.qbittorrent = {
    enable = true;
    group = "media";
    webuiPort = 8080;
  };

  systemd.services = {
    jellyfin = needsData;
    sonarr = needsData // groupWritable;
    radarr = needsData // groupWritable;
    qbittorrent = needsData // groupWritable;
  };

  environment.systemPackages = with pkgs; [
    mediainfo
    mkvtoolnix
    x264
  ];
}
