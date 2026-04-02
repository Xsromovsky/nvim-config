-- Session persistence (persisted.nvim): setup and wrapper for keymaps.
local persisted = require "persisted"

persisted.setup {
  save_dir = vim.fn.stdpath "data" .. "/sessions",
  use_git_branch = true,
  autosave = true,
  autoload = false,
  telescope = {
    reset_prompt_after_deletion = true,
  },
}

-- Load Telescope extension so :Telescope persisted works
pcall(function()
  require("telescope").load_extension "persisted"
end)

local M = {}

function M.save()
  vim.cmd "Persisted save"
end

function M.load()
  vim.cmd "Persisted load"
end

function M.load_last()
  vim.cmd "Persisted load_last"
end

function M.select()
  vim.cmd "Telescope persisted"
end

function M.delete_current()
  vim.cmd "Persisted delete_current"
end

return M
