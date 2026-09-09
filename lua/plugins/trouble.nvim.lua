return {
  {
    "folke/trouble.nvim",
    dependencies = {
      "nvim-lua/plenary.nvim",
      "nvim-telescope/telescope.nvim",
    },
    cmd = "Trouble",
    config = function()
      require("configs.trouble")()
    end,
  },
}
