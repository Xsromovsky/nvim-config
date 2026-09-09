local M = {}

function M.setup()
  require("aerial").setup({
    attach_mode = "window",
    backends = { "treesitter", "lsp", "markdown" },
    layout = {
      min_width = 28,
      max_width = { 40, 0.2 },
      default_direction = "prefer_right",
      placement = "window",
      resize_to_content = true,
    },
    lazy_load = true,
    highlight_on_jump = 300,
    highlight_closest = true,
    close_automatic_events = {},
  })
end

return M
