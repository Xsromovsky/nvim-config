-- ~/.config/nvim/lua/configs/lazygit-config.lua
local M = {}

local api = vim.api
local fn = vim.fn

local buf, win

local function project_root()
  local ok, root = pcall(fn.systemlist, "git rev-parse --show-toplevel")
  root = (ok and root and root[1]) or ""
  if root ~= "" and fnisdirectory(root) ~= 1 then
    -- fall back if command returned something weird
    root = ""
  end
  if root ~= "" then return root end
  return fn.getcwd()
end

-- safer isdirectory
function fnisdirectory(path)
  return vim.fn.isdirectory(path)
end

local function close()
  if win and api.nvim_win_is_valid(win) then
    pcall(api.nvim_win_close, win, true)
  end
  if buf and api.nvim_buf_is_valid(buf) then
    pcall(api.nvim_buf_delete, buf, { force = true })
  end  buf, win = nil, nil
end

function M.force_close()
  close()
end

function M.toggle()
  if win and api.nvim_win_is_valid(win) then
    return close()
  end

  -- create a scratch buffer
  buf = api.nvim_create_buf(false, true) -- not listed, scratch
  if not buf then return end

  -- full-screen window
  local opts = {
    relative = "editor",
    row = 0,
    col = 0,
    width = vim.o.columns,
    height = vim.o.lines,
    style = "minimal",
    border = "none",
  }
  win = api.nvim_open_win(buf, true, opts)

  -- set buffer options (use nvim_buf_set_option only for buffer options)
  pcall(api.nvim_buf_set_name, buf, "lazygit://")
  pcall(api.nvim_buf_set_option, buf, "bufhidden", "wipe")
  pcall(api.nvim_buf_set_option, buf, "buftype", "terminal")
  -- set window options with nvim_win_set_option if needed
  pcall(api.nvim_win_set_option, win, "wrap", false)

  -- start terminal with lazygit in project root
  local lazygit_cmd = vim.fn.expand("~/download/lazygit")
  local cwd = project_root()
  vim.fn.termopen({ lazygit_cmd }, { cwd = cwd })

  vim.cmd("startinsert") -- enter terminal mode

  -- buffer-local mappings: q and Esc close
  local map_opts = { noremap = true, silent = true, buffer = buf }
  -- normal-mode mapping in the terminal buffer (rare, but set)
  -- vim.keymap.set("n", "q", function() M.force_close() end, map_opts)
  -- vim.keymap.set("n", "<Esc>", function() M.force_close() end, map_opts)
  -- terminal-mode mappings
  -- vim.keymap.set("t", "q", "<C-\\><C-n>:lua require('configs.lazygit-config').force_close()<CR>", map_opts)
  -- vim.keymap.set("t", "<Esc>", "<C-\\><C-n>:lua require('configs.lazygit-config').force_close()<CR>", map_opts)
end

-- toggle mapping
-- vim.keymap.set("n", "<leader>gg", function() require("configs.lazygit-config").toggle() end, { noremap = true, silent = true })
return M

