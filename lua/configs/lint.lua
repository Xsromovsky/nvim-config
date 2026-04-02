local lint = require("lint")

-- Define which linters to use per filetype
lint.linters_by_ft = {
  python = { "flake8", "mypy"},
}

-- Optional: customize flake8 behavior
-- (nvim-lint calls the system "flake8" command, which will read from your project root config)

-- Helper: find the project root (where .flake8 or tox.ini exists)
local function find_project_root()
  local files = { ".flake8", "tox.ini", "setup.cfg", "pyproject.toml" }
  for _, file in ipairs(files) do
    local found = vim.fn.findfile(file, ".;")
    if found ~= "" then
      return vim.fn.fnamemodify(found, ":h")
    end
  end
  return vim.fn.getcwd()
end

-- Autocommand: run flake8 on save or after leaving insert mode
vim.api.nvim_create_autocmd({ "BufEnter", "BufWritePost", "InsertLeave" }, {
  pattern = "*.py",
  callback = function()
    local root = find_project_root()
    vim.fn.chdir(root)
    lint.try_lint()
  end,
})

-- Optional: keybinding to run lint manually
vim.keymap.set("n", "<leader>l", function()
  lint.try_lint()
end, { desc = "Run lint" })

