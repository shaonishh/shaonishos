{ pkgs, ... }:
{
  programs.nixvim = {
    enable = true;
    nixpkgs.config.allowUnfree = true;
    viAlias = true;
    vimAlias = true;
    defaultEditor = true;

    # leader
    globals = {
      mapleader = " ";
      maplocalleader = " ";
    };

    # options
    opts = {
      number = true;
      relativenumber = true;
      tabstop = 2;
      shiftwidth = 2;
      expandtab = true;
      smartindent = true;
      termguicolors = true;
      ignorecase = true;
      smartcase = true;
      clipboard = "unnamedplus";
      scrolloff = 8;
      signcolumn = "yes";
      undofile = true;
    };

    extraPackages = [
      pkgs.wl-clipboard
      pkgs.nixfmt
      pkgs.statix
      pkgs.deadnix
    ];

    # colorschemes
    colorschemes = {
      catppuccin = {
        enable = true;
        settings.flavour = "latte";
      };
      gruvbox.enable = true;
    };
    colorscheme = "catppuccin";

    # keymaps
    keymaps = [
      {
        mode = "n";
        key = "<leader>ff";
        action = "<cmd>Telescope find_files<cr>";
        options.desc = "Find files";
      }
      {
        mode = "n";
        key = "<leader>fg";
        action = "<cmd>Telescope live_grep<cr>";
        options.desc = "Live grep";
      }
      {
        mode = "n";
        key = "<leader>fb";
        action = "<cmd>Telescope buffers<cr>";
        options.desc = "Buffers";
      }
      {
        mode = "n";
        key = "-";
        action = "<cmd>Oil<cr>";
        options.desc = "File explorer";
      }
      {
        mode = "n";
        key = "<leader>gg";
        action = "<cmd>Neogit<cr>";
        options.desc = "Neogit";
      }
      {
        mode = "n";
        key = "<leader>gd";
        action = "<cmd>DiffviewOpen<cr>";
        options.desc = "Diffview";
      }
      {
        mode = "n";
        key = "<leader>cf";
        action = "<cmd>lua require('conform').format()<cr>";
        options.desc = "Format";
      }
      {
        mode = "n";
        key = "<leader>cs";
        action = "<cmd>!statix fix %<cr>";
        options.desc = "Statix auto-fix";
      }
    ];

    plugins = {
      # ui
      web-devicons.enable = true;
      lualine.enable = true;
      notify.enable = true;
      noice.enable = true;
      which-key.enable = true;
      indent-blankline.enable = true;
      dashboard.enable = true;
      neoscroll.enable = true;
      snacks.enable = true;

      # navigation
      telescope.enable = true;
      oil.enable = true;
      harpoon.enable = true;

      # git
      gitsigns.enable = true;
      neogit.enable = true;
      diffview.enable = true;

      # editing
      nvim-autopairs.enable = true;
      treesitter = {
        enable = true;
        settings = {
          highlight.enable = true;
          indent.enable = true;
        };
      };

      # completion
      luasnip.enable = true;
      cmp = {
        enable = true;
        autoEnableSources = true;
        settings = {
          sources = [
            { name = "nvim_lsp"; }
            { name = "luasnip"; }
            { name = "path"; }
            { name = "buffer"; }
          ];
          snippet.expand = "function(args) require('luasnip').lsp_expand(args.body) end";
          mapping = {
            "<C-Space>" = "cmp.mapping.complete()";
            "<CR>" = "cmp.mapping.confirm({ select = true })";
            "<Tab>" = "cmp.mapping(cmp.mapping.select_next_item(), { 'i', 's' })";
            "<S-Tab>" = "cmp.mapping(cmp.mapping.select_prev_item(), { 'i', 's' })";
          };
        };
      };

      # lsp
      lsp = {
        enable = true;
        servers.nil_ls = {
          enable = true;
          settings.nix.flake.autoArchive = false;
        };
      };

      # formatting and linting
      conform-nvim = {
        enable = true;
        settings = {
          formatters_by_ft = {
            nix = [ "nixfmt" ];
          };
          format_on_save = {
            timeout_ms = 1000;
            lsp_format = "fallback";
          };
        };
      };
      lint = {
        enable = true;
        lintersByFt.nix = [
          "statix"
          "deadnix"
        ];
      };

      # writing
      render-markdown.enable = true;

    };
  };
}
