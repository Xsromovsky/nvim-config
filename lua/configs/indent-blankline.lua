-- Define rainbow highlight groups
local highlight = {
  "RainbowRed",
  "RainbowYellow",
  "RainbowBlue",
  "RainbowOrange",
  "RainbowGreen",
  "RainbowViolet",
  "RainbowCyan",
}

-- Register highlight setup hook to survive colorscheme changes
local hooks = require("ibl.hooks")
hooks.register(hooks.type.HIGHLIGHT_SETUP, function()
  vim.api.nvim_set_hl(0, "RainbowRed",     { fg = "#E06C75" })
  vim.api.nvim_set_hl(0, "RainbowYellow",  { fg = "#E5C07B" })
  vim.api.nvim_set_hl(0, "RainbowBlue",    { fg = "#61AFEF" })
  vim.api.nvim_set_hl(0, "RainbowOrange",  { fg = "#D19A66" })
  vim.api.nvim_set_hl(0, "RainbowGreen",   { fg = "#98C379" })
  vim.api.nvim_set_hl(0, "RainbowViolet",  { fg = "#C678DD" })
  vim.api.nvim_set_hl(0, "RainbowCyan",    { fg = "#56B6C2" })
end)

-- Setup indent-blankline with rainbow indentation
require("ibl").setup({
  indent = {
    char = "│",
    tab_char = "│",
    highlight = highlight,
  },
  scope = {
    enabled = true,
    show_start = true,
    show_end = true,
    highlight = highlight,
  },
  -- Optional: customize whitespace if desired
  whitespace = {
    remove_blankline_trail = false,
  },
})-- Optional: register scope highlight handler (recommended for accurate scope underlines)
hooks.register(hooks.type.SCOPE_HIGHLIGHT, hooks.builtin.scope_highlight_from_extmark)
