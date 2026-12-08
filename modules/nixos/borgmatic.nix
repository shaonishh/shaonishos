{
  lib,
  config,
  pkgs,
  ...
}:
let
  cfg = config.mikoshi.backups;
in
{
  options.mikoshi.backups = {
    secretFile = lib.options.mkOption {
      type = lib.types.path;
      description = "path to sops file with credentials";
      default = config.sops.defaultSopsFile;
    };
    remotePath = lib.options.mkOption {
      type = lib.types.str;
      description = "path on remote to borg repository";
      default = "/home/borg";
    };
    remote = lib.options.mkOption {
      type = lib.types.enum [
        "storage-box"
        "carbon" # TODO: configure users and stuff
      ];
      description = "remote for backups";
      default = "storage-box";
    };
    configurations = lib.options.mkOption {
      type = lib.types.attrs;
      description = "configurations for services.borgmatic.configurations";
      default = { };
    };
    zfsCompat = lib.mkEnableOption "zfs compat permissions";
  };

  config = lib.mkIf (builtins.length (builtins.attrNames cfg.configurations) > 0) {
    # we always want a local copy of borg for inspection
    environment.systemPackages = [ pkgs.borgbackup ];

    # define secrets based on remote
    sops = {
      secrets =
        lib.genAttrs
          [
            "backups/${cfg.remote}/user" # sub-user for access to the storage box
            "backups/${cfg.remote}/port" # port for ssh to storage box
            "backups/${cfg.remote}/host" # hostname of storage box
            "backups/${cfg.remote}/key" # ssh private key to access storage box
            "backups/${cfg.remote}/host_key" # ssh host key of storage box
            "backups/${cfg.remote}/encryption_passphrase" # encryption key for borg repo
          ]
          (_: {
            sopsFile = cfg.secretFile;
          });
      # borgmatic shared configuration to provide repositories for per-application backups
      templates.borgmaticCredentials.content = ''
        storagePort=${config.sops.placeholder."backups/${cfg.remote}/port"}
        storageUser=${config.sops.placeholder."backups/${cfg.remote}/user"}
        storageHost=${config.sops.placeholder."backups/${cfg.remote}/host"}
        borgKey=${config.sops.placeholder."backups/${cfg.remote}/encryption_passphrase"}
      '';
    };

    # passthrough secrets via env
    systemd.services.borgmatic = {
      serviceConfig = {
        EnvironmentFile = config.sops.templates.borgmaticCredentials.path;
        User = "root";
        Group = "root";
      }
      # optionally, lower some restrictions to enable ZFS hooks
      // (lib.optionalAttrs cfg.zfsCompat {
        PrivateDevices = "no";
        CapabilityBoundingSet = lib.mkForce "CAP_DAC_READ_SEARCH CAP_NET_RAW CAP_SETUID CAP_SETGID CAP_SYS_ADMIN";
        SystemCallFilter = "@mount";
        NoNewPrivileges = lib.mkForce false;
      });

      # ensure the path contains all required stuff, including some optionals like systemd and podman
      path = [
        config.systemd.package # for systemctl
        pkgs.borgmatic # borgmatic itself, for good measure
      ]
      ++ (lib.optionals cfg.zfsCompat [
        pkgs.zfs
        pkgs.util-linux
      ])
      ++ (lib.optional config.virtualisation.podman.enable pkgs.podman)
      ++ (lib.optional config.services.postgresql.enable config.services.postgresql.package);
    };

    systemd.services.borgmatic-postgres-password-setup =
      lib.mkIf (config.mikoshi.postgresql.enable or false)
        {
          before = [ "borgmatic.service" ];
          wantedBy = [ "multi-user.target" ];

          path = [ config.services.postgresql.finalPackage ];

          serviceConfig = {
            Type = "oneshot";
            RemainAfterExit = true;
            User = "postgres";
          };

          script = ''
            psql -c "alter user postgres with password 'borgmatic';"
          '';
        };

    services.borgmatic = {
      enable = true;
      # NOTE: we cannot use this, because out env variables are bound to sops
      enableConfigCheck = false;

      settings.relocated_repo_access_is_ok = true;

      # extend configurations with settings for remote
      configurations = builtins.mapAttrs (
        name: backupConfig:
        lib.recursiveUpdate
          {
            repositories = [
              {
                label = cfg.remote;
                path =
                  if cfg.remote == "storage-box" then
                    "ssh://\${storageUser}@\${storageHost}:\${storagePort}${cfg.remotePath}"
                  else
                    "/hard-media/backup/borg/";
              }
            ];

            # defaults, usually overriden by backupConfig
            archive_name_format = "{hostname}-${name}-{now}";
            source_directories = [ ];

            # Passphrase to unlock the encryption key with.
            encryption_passphrase = "\${borgKey}";
            # Number of seconds between each checkpoint during a long-running backup.
            checkpoint_interval = 1800;
            # Type of compression to use when creating archives.
            compression = "zlib,6";
            # repo access may be done locally
            relocated_repo_access_is_ok = true;

            # Command to use instead of "ssh". This can be used to specify ssh options.
            ssh_command = "ssh -p \${storagePort} -i ${
              config.sops.secrets."backups/${cfg.remote}/key".path
            } -o UserKnownHostsFile=${config.sops.secrets."backups/${cfg.remote}/host_key".path}";

            # Keep all archives within this time interval. See "skip_actions" for
            # disabling pruning altogether.
            # Number of daily archives to keep.
            keep_daily = 1;
            # Number of weekly archives to keep.
            keep_weekly = 1;
            # Number of monthly archives to keep.
            keep_monthly = 6;
            # Number of yearly archives to keep.
            keep_yearly = 0;

            checks = [
              {
                name = "repository";
                frequency = "1 month";
              }
              {
                name = "archives";
                frequency = "1 month";
              }
              {
                name = "data";
                frequency = "2 month";
              }
            ];
          }
          # NOTE: backupConfig must be second to enable overrides of the defaults above
          backupConfig
      ) cfg.configurations;
    };
  };
}
