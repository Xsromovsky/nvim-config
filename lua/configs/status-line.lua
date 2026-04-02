local M = {}

M.rel_path = function()
  local buf = vim.api.nvim_get_current_buf()
  local filename = vim.api.nvim_buf_get_name(buf)
  if filename == "" then return "[No Name]" end
  local root = vim.fn.getcwd() -- project root used by NvChad (adjust if you use project.nvim or lsp)
  local rel = vim.fn.fnamemodify(filename, ":~:.") -- try home/relative first
  if vim.startswith(rel, root) then
    rel = vim.fn.fnamemodify(filename, ":." ) -- relative to cwd
  else
    rel = vim.fn.fnamemodify(filename, ":.") -- fallback
  end
  return rel
end

return M
