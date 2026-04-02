  local function py_outline()
    local ok, pickers = pcall(require, "telescope.pickers")
    if not ok then
      vim.notify("Telescope is not available", vim.log.levels.WARN)
      return
    end
    local finders = require("telescope.finders")
    local previewers = require("telescope.previewers")
    local sorters = require("telescope.sorters")
    local entry_display = require("telescope.pickers.entry_display")
    local actions = require("telescope.actions")
    local action_state = require("telescope.actions.state")

    local src_buf = vim.api.nvim_get_current_buf()
    local lines = vim.api.nvim_buf_get_lines(src_buf, 0, -1, false)
    local items = {}

    local function add_item(line_no, line_text, kind, name)
      local indent = #(line_text:match("^(%s*)") or "")
      table.insert(items, { line = line_no, kind = kind, name = name, indent = indent })
    end

    for i, line in ipairs(lines) do
      local class = line:match("^%s*class%s+([%w_]+)")
      if class then
        add_item(i, line, "class", class)
      end
      local async_def = line:match("^%s*async%s+def%s+([%w_]+)")
      local def = line:match("^%s*def%s+([%w_]+)")
      if async_def then
        add_item(i, line, "def", async_def)
      elseif def then
        add_item(i, line, "def", def)
      end
    end

    if #items == 0 then
      vim.notify("No Python classes or functions found", vim.log.levels.INFO)
      return
    end

    local function find_end_line(item)
      local start_indent = item.indent
      local start_line = item.line
      for j = start_line + 1, #lines do
        local l = lines[j]
        if not l:match("^%s*$") then
          local indent = #(l:match("^(%s*)") or "")
          if indent <= start_indent then
            return j - 1
          end
        end
      end
      return #lines
    end

    for _, item in ipairs(items) do
      item.end_line = find_end_line(item)
    end

    local displayer = entry_display.create({
      separator = " ",
      items = {
        { width = 4 },
        { width = 5 },
        { remaining = true },
      },
    })

    local function make_entry(item)
      return {
        value = item,
        ordinal = string.format("%s %s", item.kind, item.name),
        display = function(entry)
          local kind_hl = entry.value.kind == "class" and "Type" or "Function"
          return displayer({
            { string.format("%4d", entry.value.line), "LineNr" },
            { entry.value.kind, kind_hl },
            { entry.value.name, "Identifier" },
          })
        end,
      }
    end

    pickers.new({}, {
      prompt_title = "Python Outline",
      finder = finders.new_table({
        results = items,
        entry_maker = make_entry,
      }),
      sorter = sorters.get_generic_fuzzy_sorter(),
      previewer = previewers.new_buffer_previewer({
        title = "Definition",
        define_preview = function(self, entry)
          local s = entry.value.line
          local e = entry.value.end_line or s
          local slice = {}
          for i = s, e do
            slice[#slice + 1] = lines[i]
          end
          vim.api.nvim_buf_set_lines(self.state.bufnr, 0, -1, false, slice)
          vim.bo[self.state.bufnr].filetype = "python"
        end,
      }),
      attach_mappings = function(prompt_bufnr)
        actions.select_default:replace(function()
          local selection = action_state.get_selected_entry()
          actions.close(prompt_bufnr)
          if selection then
            vim.api.nvim_set_current_buf(src_buf)
            vim.api.nvim_win_set_cursor(0, { selection.value.line, 0 })
          end
        end)
        return true
      end,
    }):find()
  end

return { py_outline = py_outline }
