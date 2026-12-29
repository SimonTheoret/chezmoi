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
vim.o.splitright = true

vim.opt.listchars = {
    space = " ",
    tab = ">~",
}

vim.api.nvim_create_autocmd("TextYankPost", {
    group = vim.api.nvim_create_augroup("YankHighlight", { clear = true }),
    callback = function()
        vim.hl.hl_op()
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

key_binding("u", "noh", "Stop highlight")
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

            local s = snip.s
            local fmt = require("luasnip.extras.fmt").fmt

            local i = snip.insert_node
            local f = snip.function_node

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
            vim.lsp.config("lua_ls", {
                settings = {
                    Lua = {
                        runtime = { version = "LuaJIT" },
                        workspace = { checkThirdParty = false, library = { vim.env.VIMRUNTIME } },
                    },
                },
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
        opts = {
            bigfile = {},
            quickfile = {},
            indent = {},
            scope = {},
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
            { "<leader><leader>", pick("smart"),                                     desc = "Smart find files" },
            { "<leader>,",        pick("buffers"),                                   desc = "Buffers" },
            { "<leader>/",        pick("grep"),                                      desc = "Grep" },
            { "<leader>:",        pick("command_history"),                           desc = "Command history" },

            { "<leader>fb",       pick("buffers"),                                   desc = "Buffers" },
            { "<leader>fc",       pick("files", { cwd = "~/.local/share/chezmoi" }), desc = "Files in chezmoi" },
            { "<leader>fn",       pick("files", { cwd = "~/nixdots" }),              desc = "Files in nixdots" },
            { "<leader>ff",       pick("files"),                                     desc = "Files" },
            { "<leader>fd",       pick_files_beside_buffer,                          desc = "Files in current directory" },
            { "<leader>fA",       pick("files", { ignored = true }),                 desc = "All files" },
            { "<leader>fg",       pick("git_files"),                                 desc = "Git files" },
            { "<leader>fp",       pick("projects"),                                  desc = "Projects" },
            { "<leader>fr",       pick("recent"),                                    desc = "Recent files" },

            { "<leader>gg",       function() Snacks.lazygit() end,                   desc = "Lazygit" },
            { "<leader>gb",       pick("git_branches"),                              desc = "Git branches" },
            { "<leader>gl",       pick("git_log"),                                   desc = "Git log" },
            { "<leader>gL",       pick("git_log_line"),                              desc = "Git log line" },
            { "<leader>gf",       pick("git_log_file"),                              desc = "Git log file" },
            { "<leader>gs",       pick("git_status"),                                desc = "Git status" },
            { "<leader>gS",       pick("git_stash"),                                 desc = "Git stash" },
            { "<leader>gd",       pick("git_diff"),                                  desc = "Git diff (hunks)" },
            { "<leader>gi",       pick("gh_issue"),                                  desc = "GitHub issues (open)" },
            { "<leader>gI",       pick("gh_issue", { state = "all" }),               desc = "GitHub issues (all)" },
            { "<leader>gp",       pick("gh_pr"),                                     desc = "GitHub pull requests (open)" },
            { "<leader>gP",       pick("gh_pr", { state = "all" }),                  desc = "GitHub pull requests (all)" },

            { "<leader>sb",       pick("lines"),                                     desc = "Buffer lines" },
            { "<leader>sB",       pick("grep_buffers"),                              desc = "Grep open buffers" },
            { "<leader>sg",       pick("grep"),                                      desc = "Grep" },
            { "<leader>sw",       pick("grep_word"),                                 desc = "Grep word" },
            { "<leader>sw",       pick("grep_word", { args = {} }),                  desc = "Grep selection",             mode = "x" },

            { '<leader>s"',       pick("registers"),                                 desc = "Registers" },
            { "<leader>s/",       pick("search_history"),                            desc = "Search history" },
            { "<leader>sa",       pick("autocmds"),                                  desc = "Autocmds" },
            { "<leader>sc",       pick("command_history"),                           desc = "Command history" },
            { "<leader>sC",       pick("commands"),                                  desc = "Commands" },
            { "<leader>sd",       pick("diagnostics"),                               desc = "Workspace diagnostics" },
            { "<leader>sD",       pick("diagnostics_buffer"),                        desc = "Buffer diagnostics" },
            { "<leader>sh",       pick("help"),                                      desc = "Help pages" },
            { "<leader>sH",       pick("highlights"),                                desc = "Highlights" },
            { "<leader>si",       pick("icons"),                                     desc = "Icons" },
            { "<leader>sj",       pick("jumps"),                                     desc = "Jumps" },
            { "<leader>sk",       pick("keymaps"),                                   desc = "Keymaps" },
            { "<leader>sl",       pick("loclist"),                                   desc = "Location list" },
            { "<leader>sm",       pick("marks"),                                     desc = "Marks" },
            { "<leader>sM",       pick("man"),                                       desc = "Man pages" },
            { "<leader>sp",       pick("lazy"),                                      desc = "Plugin specs" },
            { "<leader>sq",       pick("qflist"),                                    desc = "Quickfix list" },
            { "<leader>'",        pick("resume"),                                    desc = "Resume last picker" },
            { "<leader>su",       pick("undo"),                                      desc = "Undo history" },
            { "<leader>uC",       pick("colorschemes"),                              desc = "Colorschemes" },

            { "gd",               pick("lsp_definitions"),                           desc = "Goto definition" },
            { "gD",               pick("lsp_declarations"),                          desc = "Goto declaration" },
            { "gr",               pick("lsp_references"),                            desc = "References",                 nowait = true },
            { "gI",               pick("lsp_implementations"),                       desc = "Goto implementation" },
            { "gy",               pick("lsp_type_definitions"),                      desc = "Goto type definition" },
            { "gai",              pick("lsp_incoming_calls"),                        desc = "Incoming calls" },
            { "gao",              pick("lsp_outgoing_calls"),                        desc = "Outgoing calls" },
            { "<leader>ss",       pick("lsp_symbols"),                               desc = "LSP symbols" },
            { "<leader>sS",       pick("lsp_workspace_symbols"),                     desc = "LSP workspace symbols" },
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
    {
        'nvim-lualine/lualine.nvim',
        dependencies = { 'nvim-tree/nvim-web-devicons' },
        config = function()
            require('lualine').setup({ theme = 'gruvbox_dark' })
        end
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
            set({ "n", "x" }, "<leader>s", function() mc.matchSkipCursor(1) end)
            set({ "n", "x" }, "<leader>N", function() mc.matchAddCursor(-1) end)
            set({ "n", "x" }, "<leader>S", function() mc.matchSkipCursor(-1) end)

            set({ "n", "x" }, "<c-q>", mc.toggleCursor)

            set("n", "<leader>/A", mc.searchAllAddCursors)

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
    }
}, {
    performance = {
        rtp = {
            disabled_plugins = { "gzip", "netrwPlugin", "tarPlugin", "tohtml", "tutor", "zipPlugin" },
        },
    },
})
