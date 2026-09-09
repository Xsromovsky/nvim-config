local M = {}

local function client_supports_symbols(client)
  if vim.fn.has("nvim-0.11") == 1 then
    return client:supports_method("textDocument/documentSymbol")
  end
  return client.server_capabilities.documentSymbolProvider
end

local function attach_navic(bufnr, client)
  if not client or not client_supports_symbols(client) then
    return
  end
  require("nvim-navic").attach(client, bufnr)
end

function M.setup()
  local navic = require("nvim-navic")

  navic.setup({
    highlight = true,
    safe_output = true,
    depth_limit = 5,
    separator = " › ",
  })

  local group = vim.api.nvim_create_augroup("UserNavic", { clear = true })

  vim.api.nvim_create_autocmd("LspAttach", {
    group = group,
    callback = function(args)
      local client = vim.lsp.get_client_by_id(args.data.client_id)
      attach_navic(args.buf, client)
    end,
  })

  -- Buffers that already had LSP before navic loaded
  for _, bufnr in ipairs(vim.api.nvim_list_bufs()) do
    if vim.api.nvim_buf_is_valid(bufnr) and vim.bo[bufnr].buftype == "" then
      for _, client in ipairs(vim.lsp.get_clients({ bufnr = bufnr })) do
        attach_navic(bufnr, client)
      end
    end
  end
end

function M.statusline()
  if not require("nvchad.stl.utils").is_activewin() then
    return ""
  end

  local ok, navic = pcall(require, "nvim-navic")
  if not ok or not navic.is_available() then
    return ""
  end

  return "%#NavicText# " .. navic.get_location() .. " "
end

return M
