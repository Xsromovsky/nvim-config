return {
  {
    "RRethy/vim-illuminate",
    lazy = false,
    config = function()
      require("illuminate").configure(require("configs.illuminate"))

      local function set_highlights()
        require("illuminate").set_highlight_defaults()
        vim.api.nvim_set_hl(0, "IlluminatedWordText", { underline = true, bold = true })
        vim.api.nvim_set_hl(0, "IlluminatedWordRead", { underline = true })
        vim.api.nvim_set_hl(0, "IlluminatedWordWrite", { underline = true, bold = true })
      end
      set_highlights()
      vim.api.nvim_create_autocmd("ColorScheme", {
        group = vim.api.nvim_create_augroup("UserIlluminateHL", { clear = true }),
        callback = set_highlights,
      })
    end,
  },
}
