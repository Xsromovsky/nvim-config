return {
  {
    "gbprod/yanky.nvim",
    dependencies = { "nvim-telescope/telescope.nvim" },
    event = { "TextYankPost", "BufReadPost", "BufNewFile" },
    config = function()
      require("configs.yanky").setup()
    end,
  },
}
