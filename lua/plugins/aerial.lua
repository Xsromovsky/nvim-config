return {
  {
    "stevearc/aerial.nvim",
    branch = "nvim-0.11",
    dependencies = { "nvim-treesitter/nvim-treesitter" },
    cmd = {
      "AerialToggle",
      "AerialOpen",
      "AerialClose",
      "AerialNext",
      "AerialPrev",
      "AerialGo",
    },
    config = function()
      require("configs.aerial").setup()
    end,
  },
}
