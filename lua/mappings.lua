require "nvchad.mappings"

-- add yours here

local map = vim.keymap.set

map("n", ";", ":", { desc = "CMD enter command mode" })
map("i", "jk", "<ESC>")


map('n', '<S-Home>', 'v^', { noremap = true, desc = 'Visual select to line start' })
map('n', '<S-End>', 'v$', { noremap = true, desc = 'Visual select to line end' })

-- moving lines of code in file
-- Normal mode: move current line down
map('n', '<A-Down>', ':m .+1<CR>==', { noremap = true, silent = true, desc = 'Move line down' })

-- Normal mode: move current line up  
map('n', '<A-Up>', ':m .-2<CR>==', { noremap = true, silent = true, desc = 'Move line up' })

-- Insert mode: move current line down
map('i', '<A-Down>', '<Esc>:m .+1<CR>==gi', { noremap = true, silent = true, desc = 'Move line down' })

-- Insert mode: move current line up
map('i', '<A-Up>', '<Esc>:m .-2<CR>==gi', { noremap = true, silent = true, desc = 'Move line up' })

-- Visual mode: move selected lines down
map('v', '<A-Down>', ":m '>+1<CR>gv=gv", { noremap = true, silent = true, desc = 'Move selection down' })

-- Visual mode: move selected lines up
map('v', '<A-Up>', ":m '<-2<CR>gv=gv", { noremap = true, silent = true, desc = 'Move selection up' })
-- map({ "n", "i", "v" }, "<C-s>", "<cmd> w <cr>")
map('n', '<leader>ca', "<cmd>lua vim.lsp.buf.code_action()<cr>", { desc = "Code actions" })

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


