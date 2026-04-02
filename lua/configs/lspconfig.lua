require("nvchad.configs.lspconfig").defaults()

local servers = { "html", "cssls", "pyright", "clangd"}
vim.lsp.enable(servers)

vim.lsp.config('pyright', {
  settings = {
    python = {
      analysis = {
        typeCheckingMode = "basic", -- or "strict"
        autoImportCompletions = true,
        useLibraryCodeForTypes = true,
        diagnosticMode = "openFilesOnly", -- or "workspace"
        autoSearchPaths = true,
        extraPaths = { "./src" }, -- useful for structured repos
      },
    },
  },
})
-- Clangd configuration for C++ (fixed version)
vim.lsp.config('clangd', {
  cmd = {
    "clangd",
    "--background-index",
    "--clang-tidy",
    "--header-insertion=iwyu",
    "--completion-style=detailed",
    "--function-arg-placeholders",
    "--fallback-style=llvm",
    "--suggest-missing-includes"
  },
  filetypes = { "c", "cpp", "objc", "objcpp", "cuda", "h", "hpp" },
  root_dir = require("lspconfig.util").root_pattern(
    "compile_commands.json",
    "compile_flags.txt",
    ".git",
    ".svn",
    ".hg",
    "CMakeLists.txt",
    "Makefile"
  ),
  init_options = {
    usePlaceholders = true,
    completeUnimported = true,
    clangdFileStatus = true,
  },
  -- Remove the capabilities line that was causing the error
  -- NvChad handles this automatically
})
-- read :h vim.lsp.config for changing options of lsp servers 
