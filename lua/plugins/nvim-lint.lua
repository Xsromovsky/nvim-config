-- return {
--   {
--     'mfussenegger/nvim-lint',
--     event = { 'BufReadPre', 'BufNewFile' },
--     config = function()
--       local lint = require 'lint'
--       lint.linters_by_ft = {
--         python = { 'ruff' }
--       }
--
--       -- Create autocommand which carries out the actual linting
--       -- on the specified events.
--       local lint_augroup = vim.api.nvim_create_augroup('lint', { clear = true })
--       vim.api.nvim_create_autocmd({ 'BufEnter', 'BufWritePost', 'InsertLeave' }, {
--         group = lint_augroup,
--         callback = function()
--           if vim.bo.modifiable then
--             lint.try_lint()
--           end
--         end,
--       })
--     end,
--   },
-- }
--
return {
  {
    "mfussenegger/nvim-lint",
    event = { "BufReadPre", "BufNewFile" },
    config = function()
      local lint = require("lint")
      lint.linters_by_ft = {
        python = { "ruff", "pyrefly" },
      }
      -- Optional: align CLI output with what you expect in quickfix
      -- lint.linters.mypy.args = {
      --   "--show-column-numbers",
      --   "--show-error-end",
      --   "--no-error-summary",
      --   "--no-pretty",
      -- }
      -- Optional: if mypy must run from repo root (monorepo / namespace packages)
      -- lint.linters.mypy.cwd = function() return vim.fn.getcwd() end
      local lint_augroup = vim.api.nvim_create_augroup("lint", { clear = true })
      vim.api.nvim_create_autocmd({ "BufEnter", "BufWritePost", "InsertLeave" }, {
        group = lint_augroup,
        callback = function()
          if vim.bo.modifiable then
            lint.try_lint()
          end
        end,
      })
    end,
  },
}
