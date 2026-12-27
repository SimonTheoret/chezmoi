local function pick(source, opts)
    return function()
        Snacks.picker[source](vim.deepcopy(opts))
    end
end

local function pick_files_beside_buffer()
    local dir = vim.bo.filetype == "oil" and require("oil").get_current_dir() or vim.fn.expand("%:p:h")
    Snacks.picker.files({ cwd = dir })
end

return {
    "folke/snacks.nvim",
    priority = 1000,
    lazy = false,
    ---@type snacks.Config
    opts = {
        bigfile = {},
        quickfile = {},
        indent = {},
        scope = {},
        lazygit = {
            config = {
                -- Empty commands override the ones in lazygit's own config, which would win over editPreset
                os = { edit = "", editAtLine = "", editAtLineAndWait = "", editPreset = "nvim-remote" },
            },
        },
        picker = {
            sources = {
                files = { hidden = true },
                grep = { hidden = true },
                grep_word = { hidden = true },
                projects = { dev = { "~/proj" } },
            },
        },
    },
    keys = {
        { "<leader><leader>", pick("smart"),                                    desc = "Smart find files" },
        { "<leader>,",        pick("buffers"),                                  desc = "Buffers" },
        { "<leader>/",        pick("grep"),                                     desc = "Grep" },
        { "<leader>:",        pick("command_history"),                          desc = "Command history" },

        { "<leader>fb",       pick("buffers"),                                  desc = "Buffers" },
        { "<leader>fc",       pick("files", { cwd = "~/.local/share/chezmoi" }), desc = "Files in chezmoi" },
        { "<leader>fn",       pick("files", { cwd = "~/nixdots" }),             desc = "Files in nixdots" },
        { "<leader>ff",       pick("files"),                                    desc = "Files" },
        { "<leader>fd",       pick_files_beside_buffer,                         desc = "Files in current directory" },
        { "<leader>fA",       pick("files", { ignored = true }),                desc = "All files" },
        { "<leader>fg",       pick("git_files"),                                desc = "Git files" },
        { "<leader>fp",       pick("projects"),                                 desc = "Projects" },
        { "<leader>fr",       pick("recent"),                                   desc = "Recent files" },

        { "<leader>gg",       function() Snacks.lazygit() end,                  desc = "Lazygit" },
        { "<leader>gb",       pick("git_branches"),                             desc = "Git branches" },
        { "<leader>gl",       pick("git_log"),                                  desc = "Git log" },
        { "<leader>gL",       pick("git_log_line"),                             desc = "Git log line" },
        { "<leader>gf",       pick("git_log_file"),                             desc = "Git log file" },
        { "<leader>gs",       pick("git_status"),                               desc = "Git status" },
        { "<leader>gS",       pick("git_stash"),                                desc = "Git stash" },
        { "<leader>gd",       pick("git_diff"),                                 desc = "Git diff (hunks)" },
        { "<leader>gi",       pick("gh_issue"),                                 desc = "GitHub issues (open)" },
        { "<leader>gI",       pick("gh_issue", { state = "all" }),              desc = "GitHub issues (all)" },
        { "<leader>gp",       pick("gh_pr"),                                    desc = "GitHub pull requests (open)" },
        { "<leader>gP",       pick("gh_pr", { state = "all" }),                 desc = "GitHub pull requests (all)" },

        { "<leader>sb",       pick("lines"),                                    desc = "Buffer lines" },
        { "<leader>sB",       pick("grep_buffers"),                             desc = "Grep open buffers" },
        { "<leader>sg",       pick("grep"),                                     desc = "Grep" },
        { "<leader>sw",       pick("grep_word"),                                desc = "Grep word or selection",     mode = { "n", "x" } },

        { '<leader>s"',       pick("registers"),                                desc = "Registers" },
        { "<leader>s/",       pick("search_history"),                           desc = "Search history" },
        { "<leader>sa",       pick("autocmds"),                                 desc = "Autocmds" },
        { "<leader>sc",       pick("command_history"),                          desc = "Command history" },
        { "<leader>sC",       pick("commands"),                                 desc = "Commands" },
        { "<leader>sd",       pick("diagnostics"),                              desc = "Workspace diagnostics" },
        { "<leader>sD",       pick("diagnostics_buffer"),                       desc = "Buffer diagnostics" },
        { "<leader>sh",       pick("help"),                                     desc = "Help pages" },
        { "<leader>sH",       pick("highlights"),                               desc = "Highlights" },
        { "<leader>si",       pick("icons"),                                    desc = "Icons" },
        { "<leader>sj",       pick("jumps"),                                    desc = "Jumps" },
        { "<leader>sk",       pick("keymaps"),                                  desc = "Keymaps" },
        { "<leader>sl",       pick("loclist"),                                  desc = "Location list" },
        { "<leader>sm",       pick("marks"),                                    desc = "Marks" },
        { "<leader>sM",       pick("man"),                                      desc = "Man pages" },
        { "<leader>sp",       pick("lazy"),                                     desc = "Plugin specs" },
        { "<leader>sq",       pick("qflist"),                                   desc = "Quickfix list" },
        { "<leader>sR",       pick("resume"),                                   desc = "Resume last picker" },
        { "<leader>su",       pick("undo"),                                     desc = "Undo history" },
        { "<leader>uC",       pick("colorschemes"),                             desc = "Colorschemes" },

        { "gd",               pick("lsp_definitions"),                          desc = "Goto definition" },
        { "gD",               pick("lsp_declarations"),                         desc = "Goto declaration" },
        { "gr",               pick("lsp_references"),                           desc = "References",                 nowait = true },
        { "gI",               pick("lsp_implementations"),                      desc = "Goto implementation" },
        { "gy",               pick("lsp_type_definitions"),                     desc = "Goto type definition" },
        { "gai",              pick("lsp_incoming_calls"),                       desc = "Incoming calls" },
        { "gao",              pick("lsp_outgoing_calls"),                       desc = "Outgoing calls" },
        { "<leader>ss",       pick("lsp_symbols"),                              desc = "LSP symbols" },
        { "<leader>sS",       pick("lsp_workspace_symbols"),                    desc = "LSP workspace symbols" },
    },
}
