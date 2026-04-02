require("nvchad.configs.lspconfig").defaults()

local servers = { "html", "cssls", "pyright" }
vim.lsp.enable(servers)

-- vim.lsp.config('pyright', {

-- })

-- read :h vim.lsp.config for changing options of lsp servers 
