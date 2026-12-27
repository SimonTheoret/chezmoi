-- Options
vim.opt.wrap = true
vim.opt.errorbells = false
vim.opt.undofile = true
vim.opt.incsearch = true
vim.opt.backup = false
vim.opt.swapfile = false
vim.opt.hlsearch = true
vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.signcolumn = "yes"
vim.opt.undodir = vim.env.HOME .. "/.vim/undodir"
vim.opt.timeoutlen = 300
vim.opt.updatetime = 300
vim.opt.cmdheight = 2
vim.opt.tabstop = 4
vim.opt.softtabstop = 0
vim.opt.shiftwidth = 4
vim.opt.expandtab = true
vim.opt.backspace = { "indent", "eol", "start" }
vim.opt.encoding = "UTF-8"
vim.opt.cursorline = false
vim.opt.showmode = false
vim.keymap.set({ "n", "x", "o" }, "<Space>", "<Nop>", { silent = true })
vim.g.mapleader = " "
vim.g.maplocalleader = " "
vim.g.no_ocaml_maps = 1
vim.g.no_mail_maps = 1
vim.opt.splitkeep = "screen"
vim.o.shell = "/usr/bin/env bash"

vim.opt.listchars = {
    space = " ",
    tab = ">~",
}

vim.api.nvim_create_autocmd("TextYankPost", {
    group = vim.api.nvim_create_augroup("YankHighlight", { clear = true }),
    callback = function()
        vim.hl.on_yank()
    end,
})

vim.opt.clipboard:append("unnamedplus")

if os.getenv("SSH_TTY") then
    local function paste()
        return vim.split(vim.fn.getreg('"'), "\n")
    end

    local osc52 = require("vim.ui.clipboard.osc52")
    vim.g.clipboard = {
        name = "OSC 52",
        copy = {
            ["+"] = osc52.copy("+"),
            ["*"] = osc52.copy("*"),
        },
        paste = {
            ["+"] = paste,
            ["*"] = paste,
        },
    }
end

-- Package manager
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
    vim.fn.system({
        "git",
        "clone",
        "--filter=blob:none",
        "https://github.com/folke/lazy.nvim.git",
        "--branch=stable",
        lazypath,
    })
end
vim.opt.rtp:prepend(lazypath)

-- Keymaps
vim.keymap.set("n", "Y", "y$", { noremap = true })
vim.keymap.set("n", "n", "nzz", { noremap = true })
vim.keymap.set("n", "N", "Nzz", { noremap = true })

vim.keymap.set("n", "\\", "<Plug>(MatchitNormalForward)", { desc = "Matching pair" })
vim.keymap.set("x", "\\", "<Plug>(MatchitVisualForward)", { desc = "Matching pair" })
vim.keymap.set("o", "\\", "<Plug>(MatchitOperationForward)", { desc = "Matching pair" })
vim.keymap.set({ "n", "x", "o" }, "gl", "$", { desc = "Line end" })
vim.keymap.set({ "n", "x", "o" }, "gh", "0", { desc = "Line start" })
-- matchit maps % while lazy.nvim loads the runtime plugins
vim.api.nvim_create_autocmd("User", {
    pattern = "LazyDone",
    once = true,
    callback = function()
        vim.keymap.set("n", "%", "ggVG", { desc = "Select whole file" })
    end,
})

local function key_binding(key, command, description)
    local rhs = type(command) == "function" and command or "<Cmd>" .. command .. "<CR>"
    vim.keymap.set("n", "<leader>" .. key, rhs, { desc = description })
end

key_binding("lr", vim.lsp.buf.rename, "Rename")
key_binding("lR", vim.lsp.buf.references, "Find References")
key_binding("ld", vim.lsp.buf.definition, "Go to Definition")
key_binding("la", vim.lsp.buf.code_action, "Code Action")
key_binding("le", vim.diagnostic.open_float, "Diagnostics")
key_binding("li", vim.lsp.buf.incoming_calls, "Incoming Calls")
key_binding("lo", vim.lsp.buf.outgoing_calls, "Outgoing Calls")

key_binding("Td", "Trouble diagnostics", "Diagnostics")
key_binding("Tt", "Trouble todo", "TO-DO comments")

key_binding("o", "Oil", "Edit files (oil)")
key_binding("tt",
    function()
        -- 'shell' is bash for :! commands; interactive terminals use the login shell
        local shell = vim.env.SHELL or ""
        Snacks.terminal(nil, { shell = shell ~= "" and shell or nil })
    end,
    "Toggle terminal")

-- Statusline
local augroup = vim.api.nvim_create_augroup("simon_statusline", { clear = true })

local function hl_color(name, attr)
    local hl = vim.api.nvim_get_hl(0, { name = name, link = false })
    if hl.reverse then
        attr = attr == "fg" and "bg" or "fg"
    end
    return hl[attr]
end

local function set_highlights()
    local bar = hl_color("StatusLine", "bg")
    local dark = hl_color("Normal", "bg")
    local function badge(source)
        return { fg = dark, bg = hl_color(source, "fg"), bold = true }
    end
    local function text(source)
        return { fg = hl_color(source, "fg"), bg = bar, bold = true }
    end

    vim.api.nvim_set_hl(0, "StatusLineModeNormal", badge("DiagnosticInfo"))
    vim.api.nvim_set_hl(0, "StatusLineModeInsert", badge("DiagnosticOk"))
    vim.api.nvim_set_hl(0, "StatusLineModeVisual", badge("DiagnosticWarn"))
    vim.api.nvim_set_hl(0, "StatusLineLsp", text("Constant"))
    vim.api.nvim_set_hl(0, "StatusLineDiagErr", text("DiagnosticError"))
    vim.api.nvim_set_hl(0, "StatusLineDiagWarn", text("DiagnosticWarn"))
    vim.api.nvim_set_hl(0, "StatusLineDiagInfo", text("DiagnosticInfo"))
    vim.api.nvim_set_hl(0, "StatusLineDiagHint", text("DiagnosticHint"))
end

set_highlights()
vim.api.nvim_create_autocmd("ColorScheme", { group = augroup, callback = set_highlights })

local mode_map = {
    ["n"] = "NORMAL",
    ["no"] = "N·OPERATOR",
    ["v"] = "VISUAL",
    ["V"] = "V·LINE",
    ["\22"] = "V·BLOCK",
    ["s"] = "SELECT",
    ["S"] = "S·LINE",
    ["\19"] = "S·BLOCK",
    ["i"] = "INSERT",
    ["R"] = "REPLACE",
    ["Rv"] = "V·REPLACE",
    ["c"] = "COMMAND",
    ["cv"] = "VIM·EX",
    ["ce"] = "EX",
    ["r"] = "PROMPT",
    ["rm"] = "MORE",
    ["r?"] = "CONFIRM",
    ["!"] = "SHELL",
    ["t"] = "TERMINAL",
}

local function mode()
    local mode_code = vim.api.nvim_get_mode().mode
    local mode_name = mode_map[mode_code] or mode_code
    local hl = "StatusLineModeNormal"
    if mode_code:lower():find("v") or mode_code == "\22" then
        hl = "StatusLineModeVisual"
    elseif mode_code == "i" then
        hl = "StatusLineModeInsert"
    end
    return string.format("%%#%s# %s %%* ", hl, mode_name)
end

local function git_branch_name(bufnr)
    local branch = vim.b[bufnr].gitsigns_head
    return branch and branch ~= "" and (" " .. branch) or ""
end

local function file_icon(bufnr)
    local ok, icon = pcall(function()
        local name = vim.api.nvim_buf_get_name(bufnr)
        return require("nvim-web-devicons").get_icon(name, vim.fn.fnamemodify(name, ":e"), { default = true })
    end)
    return ok and icon or ""
end

local function lsp_server(bufnr)
    local clients = vim.lsp.get_clients({ bufnr = bufnr })
    if next(clients) == nil then
        return ""
    end
    return string.format(" [%%#StatusLineLsp#%s%%*]", clients[1].name)
end

local function diagnostics(bufnr)
    local counts = vim.diagnostic.count(bufnr)

    local severity_map = {
        { count = counts[vim.diagnostic.severity.ERROR] or 0, hl = "StatusLineDiagErr" },
        { count = counts[vim.diagnostic.severity.WARN] or 0, hl = "StatusLineDiagWarn" },
        { count = counts[vim.diagnostic.severity.INFO] or 0, hl = "StatusLineDiagInfo" },
        { count = counts[vim.diagnostic.severity.HINT] or 0, hl = "StatusLineDiagHint" },
    }

    local display = {}
    for _, item in ipairs(severity_map) do
        if item.count > 0 then
            table.insert(display, string.format("%%#%s#%d%%*", item.hl, item.count))
        end
    end

    if #display > 0 then
        return " " .. table.concat(display, " ")
    end
    return ""
end

function _G.render_statusline()
    local winid = vim.g.statusline_winid
    local bufnr = vim.api.nvim_win_get_buf(winid)
    return table.concat({
        winid == vim.api.nvim_get_current_win() and mode() or "",
        "%<%f%m",
        "%=",
        git_branch_name(bufnr),
        " %l:%c ",
        file_icon(bufnr),
        lsp_server(bufnr),
        diagnostics(bufnr),
    })
end

vim.o.statusline = "%!v:lua.render_statusline()"

vim.api.nvim_create_autocmd({ "ModeChanged", "LspAttach", "LspDetach", "DiagnosticChanged" }, {
    group = augroup,
    command = "redrawstatus!",
})
vim.api.nvim_create_autocmd("User", {
    group = augroup,
    pattern = "GitSignsUpdate",
    command = "redrawstatus!",
})

-- Lazygit
local finish_command = [[nvim --server "$NVIM" --remote {{filename}} && nvim --server "$NVIM" --remote-expr "v:lua.finish_lazygit_edit(%s)"]]

--- lazygit `os` config opening files in this nvim. lazygit must quit last: quitting kills the running command.
local lazygit_os = { edit = finish_command:format(""), editAtLine = finish_command:format("{{line}}") }

---@param line? integer
function _G.finish_lazygit_edit(line)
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

-- Plugins
local function pick(source, opts)
    return function()
        Snacks.picker[source](vim.deepcopy(opts))
    end
end

local function pick_files_beside_buffer()
    local dir = vim.bo.filetype == "oil" and require("oil").get_current_dir() or vim.fn.expand("%:p:h")
    Snacks.picker.files({ cwd = dir })
end

local function set_default_highlights()
    local links = {
        MiniTablineCurrent = "TabLineSel",
        MiniTablineVisible = "TabLineSel",
        MiniTablineHidden = "TabLine",
        MiniTablineModifiedCurrent = "StatusLine",
        MiniTablineModifiedVisible = "StatusLine",
        MiniTablineModifiedHidden = "StatusLineNC",
        MiniTablineTabpagesection = "Search",
        MiniTablineFill = "Normal",
    }
    for group, target in pairs(links) do
        vim.api.nvim_set_hl(0, group, { link = target, default = true })
    end
end

local function buf_hl(buf)
    local kind = buf.is_current() and "Current" or (vim.fn.bufwinnr(buf.id) > 0 and "Visible" or "Hidden")
    return "MiniTabline" .. (buf.is_changed() and "Modified" or "") .. kind
end

require("lazy").setup({
    {
        "folke/todo-comments.nvim",
        event = { "BufReadPost", "BufNewFile" },
        dependencies = "nvim-lua/plenary.nvim",
        keys = {
            { "<leader>st", function() Snacks.picker.todo_comments() end, desc = "Todo comments" },
            {
                "<leader>sT",
                function() Snacks.picker.todo_comments({ keywords = { "TODO", "FIX", "FIXME" } }) end,
                desc = "Todo/Fix/Fixme comments",
            },
        },
        config = function()
            require("todo-comments").setup({})
        end,
    },
    {
        "lewis6991/gitsigns.nvim",
        event = { "BufReadPre", "BufNewFile" },
        dependencies = { "nvim-lua/plenary.nvim" },
        config = function()
            require('gitsigns').setup {
                on_attach = function(bufnr)
                    local gitsigns = require('gitsigns')

                    local function map(mode, l, r, opts)
                        opts = opts or {}
                        opts.buffer = bufnr
                        vim.keymap.set(mode, l, r, opts)
                    end

                    -- Navigation
                    map('n', ']c', function()
                        if vim.wo.diff then
                            vim.cmd.normal({ ']c', bang = true })
                        else
                            gitsigns.nav_hunk('next')
                        end
                    end)

                    map('n', '[c', function()
                        if vim.wo.diff then
                            vim.cmd.normal({ '[c', bang = true })
                        else
                            gitsigns.nav_hunk('prev')
                        end
                    end)

                    -- Actions
                    map('n', '<leader>hs', gitsigns.stage_hunk)
                    map('n', '<leader>hr', gitsigns.reset_hunk)

                    map('v', '<leader>hs', function()
                        gitsigns.stage_hunk({ vim.fn.line('.'), vim.fn.line('v') })
                    end)

                    map('v', '<leader>hr', function()
                        gitsigns.reset_hunk({ vim.fn.line('.'), vim.fn.line('v') })
                    end)

                    map('n', '<leader>hS', gitsigns.stage_buffer)
                    map('n', '<leader>hR', gitsigns.reset_buffer)
                    map('n', '<leader>hp', gitsigns.preview_hunk)
                    map('n', '<leader>hi', gitsigns.preview_hunk_inline)

                    map('n', '<leader>hb', function()
                        gitsigns.blame_line({ full = true })
                    end)

                    map('n', '<leader>hd', gitsigns.diffthis)

                    map('n', '<leader>hD', function()
                        gitsigns.diffthis('~')
                    end)

                    map('n', '<leader>hQ', function() gitsigns.setqflist('all') end)
                    map('n', '<leader>hq', gitsigns.setqflist)

                    -- Toggles
                    map('n', '<leader>tb', gitsigns.toggle_current_line_blame)
                    map('n', '<leader>tw', gitsigns.toggle_word_diff)

                    -- Text object
                    map({ 'o', 'x' }, 'ih', gitsigns.select_hunk)
                end
            }
        end,
    },
    {
        "nvim-treesitter/nvim-treesitter",
        branch = "main",
        lazy = false,
        build = ":TSUpdate",
        config = function()
            local treesitter = require("nvim-treesitter")

            local parsers = {
                "javascript", "typescript", "python", "lua", "rust", "go", "yaml", "typescript",
                "elixir", "markdown", "markdown_inline", "toml", "luadoc", "diff", "just", "make", "bash", "nix"
            }
            local installed = treesitter.get_installed("parsers")
            local missing = vim.tbl_filter(function(lang)
                return not vim.list_contains(installed, lang)
            end, parsers)
            if #missing > 0 then
                treesitter.install(missing)
            end

            local max_filesize = 1024 * 1024

            vim.api.nvim_create_autocmd("FileType", {
                callback = function(args)
                    local stat = vim.uv.fs_stat(vim.api.nvim_buf_get_name(args.buf))
                    if stat and stat.size > max_filesize then
                        return
                    end
                    pcall(vim.treesitter.start, args.buf)
                end,
            })
        end,
    },
    {
        "saghen/blink.cmp",
        event = "InsertEnter",
        dependencies = { "rafamadriz/friendly-snippets" },
        version = "1.*",
        opts = {
            keymap = { preset = "default" },
            snippets = { preset = "luasnip" },
            sources = {
                default = { "lsp", "path", "snippets", "buffer" },
            },
            fuzzy = { implementation = "prefer_rust_with_warning" },
        },
        opts_extend = { "sources.default" },
    },
    {
        "L3MON4D3/LuaSnip",
        event = "InsertEnter",
        keys = {
            { "<C-k>", mode = { "i", "s" } },
            { "<C-j>", mode = { "i", "s" } },
            { "<C-l>", mode = { "i", "s" } },
        },
        version = "v2.4.1",
        dependencies = { "rafamadriz/friendly-snippets" },
        config = function()
            require("luasnip.loaders.from_vscode").lazy_load()
            local snip = require("luasnip")
            local types = require("luasnip.util.types")

            local s = snip.s
            local fmt = require("luasnip.extras.fmt").fmt

            local i = snip.insert_node
            local t = snip.text_node
            local f = snip.function_node
            local c = snip.choice_node

            local rep = require("luasnip.extras").rep

            snip.config.set_config({
                history = true,
                updateevents = "TextChanged,TextChangedI",
                enable_autosnippets = true,
            })
            vim.keymap.set({ "i", "s" }, "<C-k>", function()
                if snip.expand_or_jumpable() then
                    snip.expand_or_jump()
                end
            end, { silent = true })
            vim.keymap.set({ "i", "s" }, "<C-j>", function()
                if snip.jumpable(-1) then
                    snip.jump(-1)
                end
            end, { silent = true })
            vim.keymap.set({ "i", "s" }, "<C-l>", function()
                if snip.choice_active() then
                    snip.change_choice(1)
                end
            end, { silent = true })
            snip.add_snippets("all", {
                s(
                    "changebatch",
                    fmt(
                        [[
                              "Action": "UPSERT",
                              "ResourceRecordSet": {{
                                "Name": "{}",
                                "Type": "A",
                                "TTL": 60,
                                "ResourceRecords": [
                                  {{
                                    "Value": "{}"
                                  }}
                                ]
                              }}
                            ]],
                        { i(1), i(2) }
                    )
                ),
                s(
                    "curdate",
                    f(function()
                        return os.date("%d/%m/%Y")
                    end)
                ),
            })
            snip.add_snippets("python", {
                snip.parser.parse_snippet("fn", "def $1($2) -> $3:\n    $0"),
            })
        end,
        build = "make install_jsregexp",
    },
    {
        "neovim/nvim-lspconfig",
        ft = {
            "c",
            "c.doxygen",
            "cpp",
            "cpp.doxygen",
            "objc",
            "objcpp",
            "cuda",
            "rust",
            "javascript",
            "javascriptreact",
            "typescript",
            "typescriptreact",
            "yaml",
            "yaml.docker-compose",
            "yaml.gitlab",
            "yaml.helm-values",
            "json",
            "jsonc",
            "go",
            "gomod",
            "gowork",
            "gotmpl",
            "sls",
            "dockerfile",
            "bash",
            "sh",
            "awk",
            "ocaml",
            "ocaml.interface",
            "ocaml.menhir",
            "ocaml.ocamllex",
            "dune",
            "reason",
            "elixir",
            "eelixir",
            "heex",
            "surface",
            "python",
            "lua",
            "gleam",
            "nix",
            "cmake",
            "php",
            "proto",
            "vue",
            "html",
            "css",
            "scss",
            "less",
        },
        config = function()
            local servers = {
                "gopls",
                "ty",
                "ruff",
                "docker_language_server",
                "yamlls",
                "lua_ls",
                "gleam",
                "nil_ls",
                "bashls",
                "clangd",
                "cmake",
                "phpactor",
                "protols",
                "vue_ls",
                "vtsls",
                "html",
                "cssls",
            }

            vim.lsp.semantic_tokens.enable(true)
            vim.lsp.config('ty', {
                on_init = function(client)
                    client.server_capabilities.semanticTokensProvider = nil
                end
            })
            vim.lsp.enable(servers)
        end,
    },
    {
        "mrcjkb/rustaceanvim",
        version = "^9",
        lazy = false,
    },
    {
        "folke/trouble.nvim",
        cmd = "Trouble",
        dependencies = "nvim-tree/nvim-web-devicons",
        config = function()
            require("trouble").setup({
            })
        end,
    },
    {
        "stevearc/oil.nvim",
        config = function()
            require("oil").setup({
                keymaps = {
                    ["<Del>"] = { "actions.parent", mode = "n" },
                },
            })
        end,
    },
    {
        "stevearc/conform.nvim",
        event = "BufWritePre",
        cmd = "ConformInfo",
        config = function()
            require("conform").setup({
                formatters_by_ft = {
                    lua = { "stylua" },
                    python = {
                        "ruff_fix",
                        "ruff_format",
                        "ruff_organize_imports",
                    },
                    nix = { "nixfmt" },
                    sh = { "shfmt" },
                    bash = { "shfmt" },
                    cmake = { "cmake_format" },
                    c = { "clang-format" },
                    cpp = { "clang-format" },
                    cs = { "clang-format" },
                    java = { "clang-format" },
                    cuda = { "clang-format" },
                    proto = { "clang-format" },
                    sql = { "sqruff" },
                },
                formatters = {
                    ruff_format = {
                        command = "ruff",
                        args = { "format", "--stdin-filename", "$FILENAME", "-" },
                        stdin = true,
                    },
                },
                format_on_save = {
                    timeout_ms = 500,
                    lsp_format = "fallback",
                },
            })
        end,
    },
    {
        "MagicDuck/grug-far.nvim",
        cmd = { "GrugFar", "GrugFarWithin" },
        keys = {
            { "<leader>sr", "<Cmd>GrugFar<CR>", desc = "Search and replace" },
            { "<leader>sr", ":GrugFar<CR>",     desc = "Search and replace selection", mode = "x" },
        },
        opts = {},
    },
    {
        "tpope/vim-dispatch",
        keys = {
            { "<leader>cc", ":Make ", desc = "make" }
        }
    },
    {
        "jake-stewart/multicursor.nvim",
        branch = "1.0",
        event = "VeryLazy",
        config = function()
            local mc = require("multicursor-nvim")
            mc.setup()

            local set = vim.keymap.set

            set({ "n", "x" }, "<up>", function() mc.lineAddCursor(-1) end)
            set({ "n", "x" }, "<down>", function() mc.lineAddCursor(1) end)
            set({ "n", "x" }, "<leader><up>", function() mc.lineSkipCursor(-1) end)
            set({ "n", "x" }, "<leader><down>", function() mc.lineSkipCursor(1) end)

            set({ "n", "x" }, "<leader>n", function() mc.matchAddCursor(1) end)
            set({ "n", "x" }, "<leader>q", function() mc.matchSkipCursor(1) end)
            set({ "n", "x" }, "<leader>N", function() mc.matchAddCursor(-1) end)
            set({ "n", "x" }, "<leader>Q", function() mc.matchSkipCursor(-1) end)

            set({ "n", "x" }, "<c-q>", mc.toggleCursor)

            set("n", "<leader>A", mc.searchAllAddCursors)

            set("x", "S", mc.splitCursors)

            set("x", "M", mc.matchCursors)

            mc.addKeymapLayer(function(layerSet)
                layerSet({ "n", "x" }, "<left>", mc.prevCursor)
                layerSet({ "n", "x" }, "<right>", mc.nextCursor)

                layerSet({ "n", "x" }, "<leader>x", mc.deleteCursor)

                layerSet("n", "<esc>", function()
                    if not mc.cursorsEnabled() then
                        mc.enableCursors()
                    else
                        mc.clearCursors()
                    end
                end)
            end)

            local hl = vim.api.nvim_set_hl
            hl(0, "MultiCursorCursor", { reverse = true })
            hl(0, "MultiCursorVisual", { link = "Visual" })
            hl(0, "MultiCursorSign", { link = "SignColumn" })
            hl(0, "MultiCursorMatchPreview", { link = "Search" })
            hl(0, "MultiCursorDisabledCursor", { reverse = true })
            hl(0, "MultiCursorDisabledVisual", { link = "Visual" })
            hl(0, "MultiCursorDisabledSign", { link = "SignColumn" })
        end
    },
    {
        "folke/flash.nvim",
        event = "VeryLazy",
        opts = {},
        keys = {
            {
                "<leader>w",
                mode = { "n", "x", "o" },
                function()
                    local Flash = require("flash")
                    local function format(opts)
                        return {
                            { opts.match.label1, "FlashMatch" },
                            { opts.match.label2, "FlashLabel" },
                        }
                    end
                    Flash.jump({
                        search = { mode = "search" },
                        label = { after = false, before = { 0, 0 }, uppercase = false, format = format },
                        pattern = [[\<]],
                        action = function(match, state)
                            state:hide()
                            Flash.jump({
                                search = { max_length = 0 },
                                highlight = { matches = false },
                                label = { format = format },
                                matcher = function(win)
                                    return vim.tbl_filter(function(m)
                                        return m.label == match.label and m.win == win
                                    end, state.results)
                                end,
                                labeler = function(matches)
                                    for _, m in ipairs(matches) do
                                        m.label = m.label2
                                    end
                                end,
                            })
                        end,
                        labeler = function(matches, state)
                            local labels = state:labels()
                            for m, match in ipairs(matches) do
                                match.label1 = labels[math.floor((m - 1) / #labels) + 1]
                                match.label2 = labels[(m - 1) % #labels + 1]
                                match.label = match.label1
                            end
                        end,
                    })
                end,
                desc = "Flash"
            },

            { "<leader>W", mode = { "n", "x", "o" }, function() require("flash").treesitter() end,        desc = "Flash Treesitter" },
            { "r",         mode = "o",               function() require("flash").remote() end,            desc = "Remote Flash" },
            { "R",         mode = { "o", "x" },      function() require("flash").treesitter_search() end, desc = "Treesitter Search" },
            { "<c-s>",     mode = { "c" },           function() require("flash").toggle() end,            desc = "Toggle Flash Search" },
            {
                "<leader>k",
                mode = { "n", "x", "o" },
                function()
                    require("flash").jump({
                        search = { mode = "search", max_length = 0 },
                        label = { after = { 0, 0 } },
                        pattern = "^"
                    })
                end,
                desc = "Jump Line Flash"
            },
            {
                "<leader>j",
                mode = { "n", "x", "o" },
                function()
                    require("flash").jump({
                        search = { mode = "search", max_length = 0 },
                        label = { after = { 0, 0 } },
                        pattern = "^"
                    })
                end,
                desc = "Jump Line Flash"
            },
        },
    },
    {
        "folke/snacks.nvim",
        priority = 1000,
        lazy = false,
        ---@type snacks.Config
        opts = {
            bigfile = {},
            quickfile = {},
            indent = {},
            scope = {},
            lazygit = { config = { os = lazygit_os } },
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
            { "<leader>sw",       pick("grep_word"),                                desc = "Grep word" },
            { "<leader>sw",       pick("grep_word", { args = {} }),                 desc = "Grep selection",             mode = "x" },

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
    },
    {
        'nvim-mini/mini.surround',
        event = "VeryLazy",
        version = '*',
        config = function()
            require('mini.surround').setup({
                mappings = {
                    add = 'ma',       -- Add surrounding in Normal and Visual modes
                    delete = 'md',    -- Delete surrounding
                    find = 'mf',      -- Find surrounding (to the right)
                    find_left = 'mF', -- Find surrounding (to the left)
                    highlight = 'mh', -- Highlight surrounding
                    replace = 'mr',   -- Replace surrounding

                },
            })
        end
    },
    {
        "nanozuki/tabby.nvim",
        lazy = false,
        dependencies = { "nvim-tree/nvim-web-devicons" },
        keys = {
            { "L", "<Cmd>bnext<CR>",     desc = "Next buffer" },
            { "H", "<Cmd>bprevious<CR>", desc = "Previous buffer" },
        },
        config = function()
            set_default_highlights()
            vim.api.nvim_create_autocmd("ColorScheme", {
                group = vim.api.nvim_create_augroup("simon_tabline", { clear = true }),
                callback = set_default_highlights,
            })
            vim.o.showtabline = 2

            require("tabby").setup({
                line = function(line)
                    local tabs = #vim.api.nvim_list_tabpages()
                    return {
                        tabs > 1 and { string.format(" Tab %d/%d ", vim.fn.tabpagenr(), tabs), hl = "MiniTablineTabpagesection" }
                            or "",
                        line.bufs().foreach(function(buf)
                            local icon = buf.file_icon()
                            return { " ", icon ~= "" and icon .. " " or "", buf.name(), " ", hl = buf_hl(buf) }
                        end),
                        hl = "MiniTablineFill",
                    }
                end,
                option = { buf_name = { mode = "unique" } },
            })
        end,
    },
    {
        "ellisonleao/gruvbox.nvim",
        lazy = false,
        priority = 1000,
        config = function()
            require("gruvbox").setup({
                transparent_mode = false,
            })
            vim.o.background = "dark"
            vim.cmd([[colorscheme gruvbox]])
        end
    },
}, {
    performance = {
        rtp = {
            disabled_plugins = { "gzip", "netrwPlugin", "tarPlugin", "tohtml", "tutor", "zipPlugin" },
        },
    },
})
