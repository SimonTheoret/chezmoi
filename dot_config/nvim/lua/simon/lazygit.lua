local M = {}

local finish = [[nvim --server "$NVIM" --remote {{filename}} && nvim --server "$NVIM" --remote-expr "v:lua.require'simon.lazygit'.finish_edit(%s)"]]

--- lazygit `os` config opening files in this nvim. lazygit must quit last: quitting kills the running command.
M.os = { edit = finish:format(""), editAtLine = finish:format("{{line}}") }

---@param line? integer
function M.finish_edit(line)
    if line then
        -- snacks moves the file out of the float, into the previous window
        pcall(vim.api.nvim_win_set_cursor, vim.fn.win_getid(vim.fn.winnr("#")), { line, 0 })
    end
    for _, terminal in ipairs(Snacks.terminal.list()) do
        if type(terminal.cmd) == "table" and terminal.cmd[1] == "lazygit" then
            vim.fn.chansend(vim.bo[terminal.buf].channel, "q")
        end
    end
    return ""
end

return M
