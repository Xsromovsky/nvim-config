require "nvchad.options"

-- add yours here!
local opt = vim.opt
-- opt.cursorline = true
opt.scrolloff=7

-- folding
opt.foldmethod = "expr"
-- vim.o.foldexpr = "nvim_treesitter#foldexpr()"
vim.wo.foldexpr = "v:lua.vim.treesitter.foldexpr()"
opt.foldenable = true
-- opt.foldlevel = 99
opt.foldlevelstart = 99

local o = vim.o
o.cursorlineopt ='both' -- to enable cursorline!
