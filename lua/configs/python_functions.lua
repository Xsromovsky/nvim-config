local M = {}

function M.find_python_functions()
    local functions = {}
    local current_buf = vim.api.nvim_get_current_buf()
    local lines = vim.api.nvim_buf_get_lines(current_buf, 0, -1, false)

    local def_pattern = '^%s*def%s+([%a_][%w_]*)%s*%(.-%)'
    local async_def_pattern = '^%s*async%s+def%s+([%a_][%w_]*)%s*%(.-%)'

    for i, line_text in ipairs(lines) do -- i will be 1-based line number
        local func_name = string.match(line_text, async_def_pattern)
        if not func_name then
            func_name = string.match(line_text, def_pattern)
        end
        if func_name then
            table.insert(functions, {
                line_num = i,
                line_text = line_text,
                func_name = func_name
            })
        end
    end

    return functions
end

local float_win_id = nil
local float_buf_id = nil
local functions_list = {} -- Store the list of functions for selection
local original_buffer_id = nil -- To store the buffer ID from which the command was initiated

-- function M._close_float_window()
--     if float_win_id and vim.api.nvim_win_is_valid(float_win_id) then
--         vim.api.nvim_win_close(float_win_id, true)
--         float_win_id = nil
--     end
--     if float_buf_id and vim.api.nvim_buf_is_valid(float_buf_id) then
--         vim.api.nvim_buf_delete(float_buf_id, { force = true })
--         float_buf_id = nil
--     end
--     -- Restore original buffer focus if it exists and we're not already on it
--     if original_buffer_id and vim.api.nvim_buf_is_valid(original_buffer_id) then
--         vim.api.nvim_set_current_buf(original_buffer_id)
--     end
--     original_buffer_id = nil -- Clear it after use
-- end
function M._close_float_window()
    if float_win_id and vim.api.nvim_win_is_valid(float_win_id) then
        vim.api.nvim_win_close(float_win_id, true)
        float_win_id = nil
    end
    if float_buf_id and vim.api.nvim_buf_is_valid(float_buf_id) then
        vim.api.nvim_buf_delete(float_buf_id, { force = true })
        float_buf_id = nil
    end
    -- Restore original window focus if it exists and is valid
    if original_window_id and vim.api.nvim_win_is_valid(original_window_id) then
        vim.api.nvim_set_current_win(original_window_id)
    elseif original_buffer_id and vim.api.nvim_buf_is_valid(original_buffer_id) then
        -- Fallback: if original window is gone, at least ensure the original buffer is current
        vim.api.nvim_set_current_buf(original_buffer_id)
    end
    original_buffer_id = nil -- Clear after use
    original_window_id = nil -- Clear after use
end
function M._jump_to_selected()
    local current_line_in_float = vim.api.nvim_win_get_cursor(0)[1] -- 1-based line in current window (float)
    local selected_func_data = functions_list[current_line_in_float]

    if selected_func_data then
        local target_line = selected_func_data.line_num
        local target_col = 0 -- Go to the start of the line

        -- Close the float window first
        M._close_float_window()

        -- Now, ensure we're in the original window/buffer to set cursor
        if original_window_id and vim.api.nvim_win_is_valid(original_window_id) then
            vim.api.nvim_set_current_win(original_window_id)
            vim.api.nvim_win_set_cursor(original_window_id, {target_line, target_col})
        elseif original_buffer_id and vim.api.nvim_buf_is_valid(original_buffer_id) then
            -- Fallback if original_window_id is invalid (e.g., window closed by user)
            vim.api.nvim_set_current_buf(original_buffer_id)
            -- Then set cursor in the *current* window (which now holds original_buffer_id)
            vim.api.nvim_win_set_cursor(0, {target_line, target_col})
        end
    end
end
-- function M._jump_to_selected()
--     local current_line_in_float = vim.api.nvim_win_get_cursor(0)[1] -- 1-based line in current window (float)
--     local selected_func_data = functions_list[current_line_in_float]
--
--     if selected_func_data then
--         local target_line = selected_func_data.line_num
--         local target_col = 0 -- Go to the start of the line
--
--         -- Close the float window first
--         M._close_float_window()
--
--         -- Move cursor in the *original* window/buffer
--         if original_buffer_id and vim.api.nvim_buf_is_valid(original_buffer_id) then
--             vim.api.nvim_set_current_buf(original_buffer_id)
--             vim.api.nvim_win_set_cursor(0, {target_line, target_col})
--         end
--     end
-- end

function M.show_and_jump_to_python_function()
    original_buffer_id = vim.api.nvim_get_current_buf() -- Store original buffer ID
    original_window_id = vim.api.nvim_get_current_win() -- Store original window ID
    functions_list = M.find_python_functions() -- Update the module-level functions_list

    if #functions_list == 0 then
        vim.notify("No Python functions found in this file.", vim.log.levels.INFO)
        return
    end

    local lines_to_display = {}
    local max_width = 0
    for _, func_data in ipairs(functions_list) do
        local display_line = string.format("%4d: %s", func_data.line_num, func_data.line_text)
        table.insert(lines_to_display, display_line)
        if #display_line > max_width then
            max_width = #display_line
        end
    end

    -- Create a new buffer
    float_buf_id = vim.api.nvim_create_buf(false, true) -- not listed, scratch
    vim.api.nvim_buf_set_option(float_buf_id, 'bufhidden', 'wipe')
    vim.api.nvim_buf_set_option(float_buf_id, 'buftype', 'nofile')
    vim.api.nvim_buf_set_option(float_buf_id, 'swapfile', false)
    vim.api.nvim_buf_set_lines(float_buf_id, 0, -1, false, lines_to_display)
    vim.api.nvim_buf_set_option(float_buf_id, 'modifiable', false)

    -- Calculate window position and size
    local win_height = math.min(#lines_to_display, math.floor(vim.o.lines * 0.4))
    local win_width = math.min(max_width + 4, math.floor(vim.o.columns * 0.8)) -- Add some padding
    local row = math.floor((vim.o.lines - win_height) / 2)
    local col = math.floor((vim.o.columns - win_width) / 2)

    -- Open a floating window
    float_win_id = vim.api.nvim_open_win(float_buf_id, true, {
        relative = 'editor',
        row = row,
        col = col,
        width = win_width,
        height = win_height,
        border = 'single',
        focusable = true,
        style = 'minimal'
    })

    -- Set keymaps for the floating window
    vim.api.nvim_buf_set_keymap(float_buf_id, 'n', '<CR>', '<cmd>lua require("configs.python_functions")._jump_to_selected()<CR>', { noremap = true, silent = true })
    vim.api.nvim_buf_set_keymap(float_buf_id, 'n', 'q', '<cmd>lua require("configs.python_functions")._close_float_window()<CR>', { noremap = true, silent = true })
    vim.api.nvim_buf_set_keymap(float_buf_id, 'n', '<Esc>', '<cmd>lua require("configs.python_functions")._close_float_window()<CR>', { noremap = true, silent = true })

    vim.api.nvim_set_current_win(float_win_id) -- Focus the new window
end

-- Define the Neovim command
vim.api.nvim_create_user_command(
    'FindPyFunc',
    M.show_and_jump_to_python_function,
    {
        desc = 'Finds and displays Python functions in the current file with interactive navigation',
        nargs = 0
    }
)

return M
