local lspconfig = require("lspconfig")
local util = require("lspconfig.util")

-- helper: find python interpreter in common venv locations
local function find_python_path(workspace)
  local function is_exe(path) return vim.fn.executable(path) == 1 end

  local candidates = {
    workspace .. "/.venv/bin/python",
    workspace .. "/venv/bin/python",
  }
  for _, p in ipairs(candidates) do
    if is_exe(p) then return p end
  end

  -- fall back to system python
  local sys_py = vim.fn.exepath("python3")
  if sys_py ~= "" then return sys_py end
  return vim.fn.exepath("python") or nil
end

lspconfig.pyright.setup({
  on_attach = function(client, bufnr)
    -- keep NVChad defaults if already set; add per-project keymaps here if needed
  end,
  flags = { debounce_text_changes = 150 },
  root_dir = function(fname)
    return util.root_pattern("pyproject.toml", "setup.cfg", "tox.ini", ".git")(fname)
      or util.path.dirname(fname)
  end,
  before_init = function(_, config)
    local workspace = config.root_dir or vim.fn.getcwd()
    local python_path = find_python_path(workspace)
    config.settings = config.settings or {}
    config.settings.python = config.settings.python or {}
    -- pyright expects python.pythonPath at initialization
    if python_path then
      config.settings.python.pythonPath = python_path
    end
  end,
  settings = {
    python = {
      analysis = {
        autoSearchPaths = true,
        diagnosticMode = "workspace",
        useLibraryCodeForTypes = true,
        -- extraPaths = { "src", "." }, -- adjust if your project uses other folders
      },
    },
  },
})
