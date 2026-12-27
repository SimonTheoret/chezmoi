local M = {}

local finish = [[nvim --server "$NVIM" --remote {{filename}} && nvim --server "$NVIM" --remote-expr "v:lua.require'simon.lazygit'.finish_edit(%s)"]]

--- lazygit `os` config opening files in this nvim. lazygit must quit last: quitting kills the running command.
M.os = { edit = finish:format(""), editAtLine = finish:format("{{line}}") }

---@param line? integer
function M.finish_edit(line)
    if line then
        -- snacks moves a newly opened file from the float to the previous window; an already visible one is focused
        local in_float = vim.api.nvim_win_get_config(0).relative ~= ""
        local win = in_float and vim.fn.win_getid(vim.fn.winnr("#")) or 0
        pcall(vim.api.nvim_win_set_cursor, win, { line, 0 })
    end
    for _, terminal in ipairs(Snacks.terminal.list()) do
        if type(terminal.cmd) == "table" and terminal.cmd[1] == "lazygit" then
            vim.fn.chansend(vim.bo[terminal.buf].channel, "q")
        end
    end
    return ""
end

return M
