require "nvchad.mappings"

-- add yours here
local map = vim.keymap.set
local opts = { noremap = true, silent = true }
local finder = require("configs.python_funcs")
map("n", ";", ":", { desc = "CMD enter command mode" })
map("i", "jk", "<ESC>")
-- Normal mode: Shift+Home -> visual select to start of line
map('n', '<S-Home>', 'v^', {silent = true})

-- Normal mode: Shift+End -> visual select to end of line
map('n', '<S-End>', 'v$', {silent = true})


-- Finer adjustments with Shift
map("n", "<A-S-Right>", "<C-w>>", opts)   -- Alt+Shift+Right : +1
map("n", "<A-S-Left>",  "<C-w><", opts)   -- Alt+Shift+Left  : -1
-- map({ "n", "i", "v" }, "<C-s>", "<cmd> w <cr>")

-- vim-illuminate: Alt+n/p unreliable in tmux; use ]r/[r instead
map("n", "]r", function()
  require("illuminate").goto_next_reference(false)
end, vim.tbl_extend("force", opts, { desc = "Next illuminated reference" }))
map("n", "[r", function()
  require("illuminate").goto_prev_reference(false)
end, vim.tbl_extend("force", opts, { desc = "Prev illuminated reference" }))

-- trouble.nvim
-- map("n", "<leader>dd", "<cmd>Trouble diagnostics toggle<cr>",
--   vim.tbl_extend("force", opts, { desc = "Trouble workspace diagnostics" }))
map("n", "<leader>dd", "<cmd>Trouble diagnostics toggle filter.buf=0<cr>",
  vim.tbl_extend("force", opts, { desc = "Trouble buffer diagnostics" }))
map("n", "<leader>dq", "<cmd>Trouble close<cr>",
  vim.tbl_extend("force", opts, { desc = "Close Trouble" }))
map("n", "<leader>dn", "<cmd>Trouble next<cr>",
  vim.tbl_extend("force", opts, { desc = "Trouble next item" }))
map("n", "<leader>dp", "<cmd>Trouble prev<cr>",
  vim.tbl_extend("force", opts, { desc = "Trouble prev item" }))

-- yanky.nvim
map("n", "<leader>yy", function()
  require("configs.yanky").telescope_history()
end, vim.tbl_extend("force", opts, { desc = "Yank history (Telescope)" }))
map("n", "[y", function()
  require("configs.yanky").ring_prev()
end, vim.tbl_extend("force", opts, { desc = "Previous yank entry" }))
map("n", "]y", function()
  require("configs.yanky").ring_next()
end, vim.tbl_extend("force", opts, { desc = "Next yank entry" }))

-- Git keymaps
map('n', '<leader>gd', function() require('gitsigns').diffthis() end, { noremap = true, silent = true, desc = "GitSigns diffthis" })
map('n', '<leader>gf', function() require('gitsigns').blame() end, { noremap = true, silent = true, desc = "GitSigns blame" })
map('n', '<leader>gb', function() require('gitsigns').toggle_current_line_blame() end, { noremap = true, silent = true, desc = "Toggle GitSigns current line blame" })
map('n', '<leader>gw', function() require('gitsigns').toggle_word_diff() end, { noremap = true, silent = true, desc = "Toggle GitSigns word diff" })

map("n", "<leader>gg", function() require("configs.lazygit-config").toggle() end, { noremap = true, silent = true })
-- terminal
-- map('t', "<Esc>", "<C-\\><C-n>", opts)

-- moving lines
map('n', '<A-Down>', ':m .+1<CR>==', opts)
map('n', '<A-Up>',   ':m .-2<CR>==', opts)
-- moving selected lines in visual mode.
map('v', '<A-Down>', ":m '>+1<CR>gv=gv", opts)
map('v', '<A-Up>',   ":m '<-2<CR>gv=gv", opts)

-- file path
map('n', '<leader>fp', function()
  local f = vim.api.nvim_buf_get_name(0)
  if f == "" then vim.notify("No file") return end
  local rel = vim.fn.fnamemodify(f, ':.') -- relative to cwd
  vim.notify(string.format("Relative: %s\nFull: %s", rel, f), vim.log.levels.INFO, {title="File Path"})
end, { noremap=true, silent=true, desc="Show file path (cwd-relative and full)" })

-- aerial.nvim (replaces daily use of python_funcs on <leader>pf)
map("n", "<leader>pf", "<cmd>AerialToggle!<cr>",
  vim.tbl_extend("force", opts, { desc = "Symbol outline (aerial)" }))
map("n", "<leader>po", finder.py_outline,
  vim.tbl_extend("force", opts, { desc = "Python outline (Telescope backup)" }))
map("n", "<leader>pj", "<cmd>AerialNext<cr>",
  vim.tbl_extend("force", opts, { desc = "Next symbol (aerial)" }))
map("n", "<leader>pk", "<cmd>AerialPrev<cr>",
  vim.tbl_extend("force", opts, { desc = "Prev symbol (aerial)" }))

-- copilot keymaps
map('i', '<M-C-Down>', 'copilot#Accept("\\<CR>")', {
  expr = true,
  replace_keycodes = false
})
vim.g.copilot_no_tab_map = true

map("n", "<leader>cp", function()
  local f = vim.api.nvim_buf_get_name(0)
  if f == "" then vim.notify("No file") return end
  local path = vim.fn.fnamemodify(f, ':.')
  vim.fn.setreg("+", path)
  print("Copied: " .. path)
end, { desc = "Copy file path" })

-- Session persistence (persisted.nvim)
map("n", "<leader>ss", function() require("configs.sessions").save() end, { noremap = true, silent = true, desc = "Session save" })
map("n", "<leader>sl", function() require("configs.sessions").load() end, { noremap = true, silent = true, desc = "Session load" })
map("n", "<leader>sL", function() require("configs.sessions").load_last() end, { noremap = true, silent = true, desc = "Session load last" })
map("n", "<leader>sp", function() require("configs.sessions").select() end, { noremap = true, silent = true, desc = "Session pick (Telescope)" })
map("n", "<leader>sd", function() require("configs.sessions").delete_current() end, { noremap = true, silent = true, desc = "Session delete" })

map("n", "]f", function() vim.fn.search([[\v^\s*(async\s+)?def\s+]], "W") end, { desc = "Next python function" })
map("n", "[f", function() vim.fn.search([[\v^\s*(async\s+)?def\s+]], "bW") end, { desc = "Prev python function" })
map("n", "]c", function() vim.fn.search([[\v^\s*class\s+]], "W") end, { desc = "Next python class" })
map("n", "[c", function() vim.fn.search([[\v^\s*class\s+]], "bW") end, { desc = "Prev python class" })

-- tmux-navigator mappings
map("n", "<C-h>", "<cmd>TmuxNavigateLeft<cr>", { desc = "window left" })
map("n", "<C-j>", "<cmd>TmuxNavigateDown<cr>", { desc = "window down" })
map("n", "<C-k>", "<cmd>TmuxNavigateUp<cr>", { desc = "window up" })
map("n", "<C-l>", "<cmd>TmuxNavigateRight<cr>", { desc = "window right" })

-- terminal mode navigation
map("t", "<C-h>", "<C-\\><C-N><cmd>TmuxNavigateLeft<cr>", { desc = "window left" })
map("t", "<C-j>", "<C-\\><C-N><cmd>TmuxNavigateDown<cr>", { desc = "window down" })
map("t", "<C-k>", "<C-\\><C-N><cmd>TmuxNavigateUp<cr>", { desc = "window up" })
map("t", "<C-l>", "<C-\\><C-N><cmd>TmuxNavigateRight<cr>", { desc = "window right" })
