return {
  {
    "olimorris/persisted.nvim",
    lazy = false,
    config = function()
      require "configs.sessions"
    end,
  },
  {
    "stevearc/conform.nvim",
    -- event = 'BufWritePre', -- uncomment for format on save
    opts = require "configs.conform",
  },

  -- These are some examples, uncomment them if you want to see them work!
  {
    "neovim/nvim-lspconfig",
    config = function()
      require "configs.lspconfig"
    end,
  },
  -- { "jose-elias-alvarez/null-ls.nvim", dependencies = { "nvim-lua/plenary.nvim" } },
  -- test new blink
  { import = "nvchad.blink.lazyspec" },
  -- {
  --   "github/copilot.vim",
  --   event = "VeryLazy",
  --   -- cmd = "Copilot",
  --   -- event "InsertEnter",
  --   -- init = function()
  --   --   vim.cmd("Copilot disable")
  --   -- end,
  -- },
  {
  	"nvim-treesitter/nvim-treesitter",
  	opts = {
  		ensure_installed = {
  			"vim", "lua", "vimdoc",
        "html", "css", "python", "rust",
        "markdown", "markdown_inline",
  		},
  	},
  },
}
