local M = {}

local setup_done = false

function M.ensure_loaded()
  require("lazy").load({ plugins = { "yanky.nvim" } })
end

function M.telescope_history()
  M.ensure_loaded()
  require("telescope").extensions.yank_history.yank_history()
end

function M.ring_prev()
  M.ensure_loaded()
  vim.api.nvim_feedkeys(
    vim.api.nvim_replace_termcodes("<Plug>(YankyPreviousEntry)", true, false, true),
    "n",
    false
  )
end

function M.ring_next()
  M.ensure_loaded()
  vim.api.nvim_feedkeys(
    vim.api.nvim_replace_termcodes("<Plug>(YankyNextEntry)", true, false, true),
    "n",
    false
  )
end

function M.setup()
  if setup_done then
    return
  end
  setup_done = true

  require("yanky").setup({
    ring = {
      history_length = 100,
      storage = "shada",
      sync_with_numbered_registers = true,
      ignore_registers = { "_" },
    },
    system_clipboard = {
      sync_with_ring = true,
    },
    highlight = {
      on_put = true,
      on_yank = true,
      timer = 500,
    },
    picker = {
      telescope = {
        use_default_mappings = true,
      },
    },
  })

  pcall(function()
    require("telescope").load_extension("yank_history")
  end)
end

return M
