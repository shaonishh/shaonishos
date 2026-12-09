{
  description = "shaonishos: one flake, one machine, fully declarative";

  inputs = {
    # shaonishos inputs
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    noctalia.url = "github:noctalia-dev/noctalia/cachix";

    noctalia-greeter = {
      url = "github:noctalia-dev/noctalia-greeter";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    noctalia-plugins = {
      url = "github:noctalia-dev/official-plugins";
      flake = false;
    };

    community-plugins = {
      url = "github:noctalia-dev/community-plugins";
      flake = false;
    };

    luciole.url = "github:noctalia-dev/luciole";

    pjsk-cursors = {
      url = "github:MystiaFin/pjsk-cursors-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixvim.url = "github:nix-community/nixvim";

    treefmt = {
      url = "github:numtide/treefmt-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-index-database = {
      url = "github:nix-community/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # saygo-png flake inputs
    nixpkgs-u.url = "github:nixos/nixpkgs/nixos-unstable";

    nixpkgs-gpu.url = "github:nixos/nixpkgs/d4f25a3e562008648d45bcf2d70bcc7422cad84e";

    crane.url = "github:ipetkov/crane";

    agent-sandbox = {
      url = "github:archie-judd/agent-sandbox.nix";
      inputs.nixpkgs.follows = "nixpkgs-u";
    };

    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs-u";
    };

    systems.url = "github:nix-systems/x86_64-linux";

    process = {
      url = "github:saygo-png/process/sayfork";
      flake = false;
    };

    niceHaskell = {
      url = "github:saygo-png/nice-nixpkgs-haskell";
      inputs = {
        nixpkgs.follows = "nixpkgs-u";
        systems.follows = "systems";
        treefmt-nix.follows = "treefmt-nix";
      };
    };

    nixos-hardware = {
      url = "github:nixos/nixos-hardware";
      inputs.nixpkgs.follows = "nixpkgs-u";
    };

    impermanence = {
      url = "github:nix-community/impermanence";
      inputs = {
        nixpkgs.follows = "";
        home-manager.follows = "";
      };
    };

    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs-u";
    };

    drugtracker2 = {
      url = "github:saygo-png/drugTracker2";
      inputs = {
        treefmt-nix.follows = "treefmt-nix";
        nixpkgs.follows = "nixpkgs-u";
        systems.follows = "systems";
        niceHaskell.follows = "niceHaskell";
      };
    };

    saywallpaper = {
      url = "github:saygo-png/Saywallpaper";
      inputs = {
        treefmt-nix.follows = "treefmt-nix";
        nixpkgs.follows = "nixpkgs-u";
        systems.follows = "systems";
        niceHaskell.follows = "niceHaskell";
      };
    };

    saybar = {
      url = "github:saygo-png/saybar";
      inputs = {
        treefmt-nix.follows = "treefmt-nix";
        nixpkgs.follows = "nixpkgs-u";
        systems.follows = "systems";
        niceHaskell.follows = "niceHaskell";
        hs-bindgen.inputs.flake-parts.follows = "flake-parts";
      };
    };

    stylix = {
      url = "github:danth/stylix";
      inputs = {
        nixpkgs.follows = "nixpkgs-u";
        systems.follows = "systems";
        flake-parts.follows = "flake-parts";

        nur.follows = "";
        base16-fish.follows = "";
        base16-helix.follows = "";
        base16-vim.follows = "";
        firefox-gnome-theme.follows = "";
        tinted-kitty.follows = "";
        tinted-schemes.follows = "";
        tinted-tmux.follows = "";
        tinted-zed.follows = "";
        gnome-shell.follows = "";
      };
    };

    zlequalizer = {
      url = "github:saygo-png/ZLEqualizer-nix";
      inputs.nixpkgs.follows = "nixpkgs-u";
    };

    gruvbox-vesktop = {
      url = "github:shvedes/discord-gruvbox";
      flake = false;
    };

    firefox-addons = {
      url = "gitlab:rycee/nur-expressions?dir=pkgs/firefox-addons";
      inputs.nixpkgs.follows = "nixpkgs-u";
    };

    treefmt-nix = {
      url = "github:numtide/treefmt-nix";
      inputs.nixpkgs.follows = "nixpkgs-u";
    };

    # sab131x flake inputs
    nixdatifier = {
      url = "github:Muddyblack/nixdatifier";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-flatpak.url = "github:gmodena/nix-flatpak/?ref=latest";

    # ================= extra inputs (merged from the 277-line paste) =================
    # Names already present above (nix-index-database, treefmt-nix, firefox-addons,
    # nixos-hardware, flake-parts, impermanence, crane, process, drugtracker2,
    # zlequalizer, systems) are intentionally NOT repeated: a duplicate name is a hard error.

    # --- secrets ---
    agenix = {
      url = "github:ryantm/agenix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # --- theming / shell / launchers ---
    matugen = {
      url = "github:InioX/Matugen";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-colors = {
      url = "github:misterio77/nix-colors";
      inputs.nixpkgs-lib.follows = "flake-parts/nixpkgs-lib";
    };
    sherlock = {
      url = "github:Skxxtz/sherlock";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    elephant.url = "github:abenz1267/elephant";
    walker = {
      url = "github:abenz1267/walker";
      inputs.elephant.follows = "elephant";
    };
    ambxst.url = "github:Axenide/Ambxst";
    wallpapers = {
      url = "github:NotAShelf/wallpkgs";
      flake = false;
    };
    moonlight = {
      url = "github:moonlight-mod/moonlight";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # --- flake structure / wrappers ---
    import-tree.url = "github:vic/import-tree";
    import-tree-denful.url = "github:denful/import-tree";
    flake-file.url = "github:denful/flake-file";
    den.url = "github:vic/den/v0.10.0";
    flake-aspects.url = "github:vic/flake-aspects/v0.5.0";
    wrappers = {
      url = "github:lassulus/wrappers";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # viperML/wrapper-manager moved from GitHub to Codeberg (notice in its old README)
    wrapper-manager.url = "git+https://codeberg.org/viperML/wrapper-manager";
    utils.url = "github:numtide/flake-utils";

    # --- editor ---
    nvf = {
      url = "github:notashelf/nvf";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    outline-treesitter-provider-nvim = {
      url = "github:epheien/outline-treesitter-provider.nvim";
      flake = false;
    };

    # --- system / hardware / boot ---
    lanzaboote = {
      url = "github:nix-community/lanzaboote/v1.1.0";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-ld = {
      url = "github:Mic92/nix-ld";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-alien = {
      url = "github:thiagokokada/nix-alien";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.nix-index-database.follows = "nix-index-database";
    };
    nixos-facter-modules.url = "github:nix-community/nixos-facter-modules";
    watt.url = "github:NotAShelf/watt";
    maccel.url = "github:Gnarus-G/maccel";
    scx_cake = {
      url = "github:michaelBelsanti/scx?dir=.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    srvos = {
      url = "github:nix-community/srvos";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    microvm = {
      url = "github:microvm-nix/microvm.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # --- nix tooling / caches ---
    ncro = {
      url = "github:feel-co/ncro";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    ncro-http-compression = {
      url = "github:Chaostheorie/ncro/cr-http-compression";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    niks3 = {
      url = "github:Mic92/niks3";
      inputs.nixpkgs.follows = "nixpkgs-u";
    };

    # --- games ---
    nix-minecraft = {
      url = "github:Infinidoge/nix-minecraft";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # --- third-party personal repos (github ones verified to exist; the
    # codeberg / git.cobalt.rocks ones could NOT be verified from my sandbox) ---
    alanp-web = {
      url = "github:alanpq/website";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    enigmatica = {
      url = "git+https://codeberg.org/Liyua/enigmatica-flake";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.flake-parts.follows = "flake-parts";
      inputs.import-tree.follows = "import-tree";
    };
    wallpapers-cobalt = {
      url = "gitlab:cobalt/wallpapers/main?host=git.cobalt.rocks";
      flake = false;
    };
    ipp-rmapi = {
      url = "gitlab:cobalt/ipp-rmapi/main?host=git.cobalt.rocks";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        utils.follows = "utils";
      };
    };
    keeplink-exporter = {
      url = "gitlab:cobalt/keeplink-exporter/cr-multi?host=git.cobalt.rocks";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        utils.follows = "utils";
      };
    };
  };


  outputs =
    {
      self,
      nixpkgs,
      nixpkgs-u,
      systems,
      ...
    }@inputs:
    let
      system = "x86_64-linux";
      username = "shaonishos";
      palette = import ./lib/palette.nix;

      # shaonishos outputs
      mine = {
        nixosConfigurations.shaonishos = nixpkgs.lib.nixosSystem {
          inherit system;
          specialArgs = { inherit inputs username palette; };
          modules = [ ./hosts/shaonishos ];
        };
      };

      # saygo-png outputs
      saygo =
        let
          nixpkgs = nixpkgs-u;

          inherit (nixpkgs) lib;

          eachSystem = lib.genAttrs (import systems);
          pkgsFor = nixpkgs.legacyPackages;

          treefmtEval = eachSystem (
            system: inputs.treefmt-nix.lib.evalModule pkgsFor.${system} ./lib/treefmt.nix
          );

          devEnvs = pkgs: {
            typst = [
              pkgs.typst
              pkgs.tinymist
            ];
          };
        in
        {
          formatter = eachSystem (system: treefmtEval.${system}.config.build.wrapper);

          packages = eachSystem (system: {
            saygo-utils = pkgsFor.${system}.callPackage ./saygo-utils {
              niceHaskell = inputs.niceHaskell.outputs.niceHaskell.${system};
              processSrc = inputs.process;
            };
          });

          devShells = eachSystem (
            system:
            let
              pkgs = pkgsFor.${system};
              hPkgs = pkgs.haskellPackages;
            in
            {
              haskellShell = pkgs.mkShell {
                inputsFrom = [ self.packages.${system}.saygo-utils.env ];
                env = {
                  RUNTIME_INPUTS = self.packages.${system}.saygo-utils.runtimeInputs;
                }
                // self.packages.${system}.saygo-utils.shellEnv;
                buildInputs = [ pkgs.zlib ];
                packages = [
                  hPkgs.cabal-install
                  hPkgs.haskell-language-server
                ];
              };
            }
          );

          apps = eachSystem (
            system:
            lib.mapAttrs (name: drv: {
              type = "app";
              program = "${drv}/bin/${name}";
              meta.description = "Utility";
            }) self.packages.${system}.saygo-utils.programs
          );

          checks = eachSystem (system: {
            formatting = treefmtEval.${system}.config.build.check self;
          });

          devEnvs = eachSystem (
            system:
            let
              pkgs = pkgsFor.${system};
              mkEnvs = lib.mapAttrs (
                name: paths:
                pkgs.buildEnv {
                  name = "dev-env-${name}";
                  inherit paths;
                }
              );
            in
            mkEnvs (devEnvs pkgs)
          );
        };
    in
    {
      inherit (saygo)
        formatter
        packages
        devShells
        apps
        devEnvs
        checks
        ;

      inherit (mine) nixosConfigurations;
    };
}
