local options = {
  formatters_by_ft = {
    lua = { "stylua" },
    python = { "black" }
    -- css = { "prettier" },
    -- html = { "prettier" },
  },
  default_format_opts = {
    timeout_ms = 10000,
    lsp_format = "fallback",
  },

  -- format_on_save = {
  --   -- These options will be passed to conform.format()
  --   timeout_ms = 500,
  --   lsp_fallback = true,
  -- },
}

return options
