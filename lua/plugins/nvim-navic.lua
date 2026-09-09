return {
  {
    "SmiteshP/nvim-navic",
    dependencies = { "neovim/nvim-lspconfig" },
    lazy = false,
    config = function()
      require("configs.navic").setup()
    end,
  },
}
