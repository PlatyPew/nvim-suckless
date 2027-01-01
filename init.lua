vim.loader.enable()

vim.pack.add({
    { src = 'https://github.com/echasnovski/mini.nvim', version = 'stable' },
    'https://github.com/folke/flash.nvim',
    'https://github.com/nvim-treesitter/nvim-treesitter-textobjects',
    'https://github.com/folke/snacks.nvim',
    'https://github.com/chrisgrieser/nvim-spider',
    { src = 'https://github.com/PlatyPew/nvim-treesitter-locals', version = vim.version.range('*') },
})

local query_url = "https://raw.githubusercontent.com/romus204/tree-sitter-manager.nvim/966c28dbc68fc99c82c51a64b6ec37f420aab880/runtime/queries/"
local query_base = { javascript = "ecma,jsx,", typescript = "ecma,", tsx = "ecma,jsx,typescript," }
vim.api.nvim_create_autocmd({ "FileType", "LspAttach" }, { callback = function(a)
    local lang = vim.treesitter.language.get_lang(vim.bo[a.buf].filetype) or ""
    if not vim.treesitter.language.add(lang) then return end
    if #vim.api.nvim_get_runtime_file("queries/" .. lang .. "/highlights.scm", false) == 0 then
        vim.system({ "curl", "-fsSL", "--fail-early", "--skip-existing", "--remove-on-error", "--max-time", "10", "--create-dirs",
            "-o", vim.fn.stdpath("data") .. "/site/queries/#1/#2.scm",
            query_url .. "{" .. (query_base[lang] or "") .. lang .. "}/{folds,highlights}.scm" }):wait()
    end
    vim.treesitter.start(a.buf)
    vim.wo[0][0].foldmethod = "expr"
end })

local palette = { base00 = "#1e1e2e", base01 = "#181825", base02 = "#313244", base03 = "#45475a", base04 = "#585b70", base05 = "#cdd6f4", base06 = "#f5e0dc", base07 = "#b4befe", base08 = "#f38ba8", base09 = "#fab387", base0A = "#f9e2af", base0B = "#a6e3a1", base0C = "#94e2d5", base0D = "#89b4fa", base0E = "#cba6f7", base0F = "#f2cdcd"}

local opt = vim.o
local remap = vim.keymap.set

local function has_cursors()
    return #vim.api.nvim_buf_get_extmarks(0, vim.api.nvim_create_namespace("nvim.multicursor"), 0, -1, { limit = 1 }) > 0
end

require("mini.basics").setup({ mappings = { windows = true } })
require("mini.base16").setup({ palette = palette })
for _, name in ipairs({ "icons", "sessions", "statusline", "tabline", "files" }) do
    require("mini." .. name).setup()
end
MiniIcons.mock_nvim_web_devicons()

opt.expandtab = true
opt.list = true
opt.listchars = "tab:»·,trail:·,nbsp:·"
opt.relativenumber = true
opt.shiftwidth = 4
opt.softtabstop = 4
opt.spelllang = "en_gb"
opt.tabstop = 4
opt.foldenable = false
opt.foldexpr = "v:lua.vim.treesitter.foldexpr()"
opt.updatetime = 50
opt.whichwrap = "b,s,<,>,h,l"
opt.wrap = true
opt.cmdheight = 0
opt.showcmdloc = "statusline"
opt.undodir = vim.fn.stdpath("cache") .. "/undotree"

require("mini.completion").setup({
    window = { info = { border = "double" }, signature = { border = "double" } },
})
require("snacks").setup({
    bigfile = {}, indent = {}, input = {}, notifier = {}, quickfile = {},
    picker = { win = { input = { b = { minicompletion_disable = true } } } },
    dashboard = {
        preset = {
            header = [[
  ____             _    _               
 / ___| _   _  ___| | _| | ___  ___ ___ 
 \___ \| | | |/ __| |/ / |/ _ \/ __/ __|
  ___) | |_| | (__|   <| |  __/\__ \__ \
 |____/ \__,_|\___|_|\_\_|\___||___/___/]],
        },
        sections = {
            { section = "header" },
            { icon = " ", title = "Keymaps", section = "keys", indent = 2, padding = 1 },
            { icon = " ", title = "Recent Files", section = "recent_files", indent = 2, padding = 1 },
            { icon = " ", title = "Projects", section = "projects", indent = 2, padding = 1 },
        },
    },
})

vim.schedule(function()
    for _, name in ipairs({ "align", "bracketed", "cursorword", "extra", "git", "splitjoin", "trailspace" }) do
        require("mini." .. name).setup()
    end
    require("mini.move").setup({ mappings = { left = "H", down = "J", up = "K", right = "L" } })
    require("mini.pairs").setup({ modes = { command = true } })
    MiniIcons.tweak_lsp_kind()

    remap({ "n", "x" }, ";", ":")
    remap("n", "n", "nzzzv")
    remap("n", "N", "Nzzzv")
    remap("n", "<C-d>", "<C-d>zz")
    remap("n", "<C-u>", "<C-u>zz")
    remap("x", "p", "P")
    remap("i", ",", ",<C-g>u")
    remap("i", ".", ".<C-g>u")
    remap({ "n", "x" }, "<Leader>y", '"+y', { desc = "Yank to clipboard" })
    remap({ "n", "x" }, "<Leader>Y", '"+y$', { desc = "Yank line end to clipboard" })
    remap("v", "<", "<gv")
    remap("v", ">", ">gv")
    remap("t", "<C-Esc>", "<C-\\><C-n>")

    remap("n", "i", function() return not has_cursors() and #vim.fn.getline(".") == 0 and [["_cc]] or "i" end, { expr = true })
    remap("i", "<Tab>", function() return vim.fn.pumvisible() == 1 and "<C-n>" or "<Tab>" end, { expr = true })
    remap("i", "<S-Tab>", function() return vim.fn.pumvisible() == 1 and "<C-p>" or "<S-Tab>" end, { expr = true })

    vim.api.nvim_create_user_command("W", "write !sudo tee %", {})

    remap("n", "<Leader>o", function() MiniFiles.open() end, { desc = "File explorer" })
    remap({ "n", "x" }, "<Leader>bq", function() Snacks.bufdelete() end, { desc = "Delete buffer" })
    remap({ "n", "x" }, "<Leader>bQ", function() Snacks.bufdelete.other() end, { desc = "Delete other buffers" })
    remap({ "n", "x" }, "<Leader>gb", function() Snacks.git.blame_line() end, { desc = "Blame line" })
    remap({ "n", "x" }, "<Leader>u", function() Snacks.picker.undo() end, { desc = "Undo history" })
    remap({ "n", "x" }, "<Leader>t", function() Snacks.terminal.toggle() end, { desc = "Terminal" })
    remap({ "n", "x" }, "<C-p>", function() Snacks.picker.smart({ hidden = true }) end)
    remap({ "n", "x" }, "<C-g>", function() Snacks.picker.grep({ hidden = true }) end)

    local git_log_cmd = [[Git log --pretty=format:\%h\ \%as\ │\ \%s --topo-order]]
    remap("n", "<Leader>gS", "<Cmd>Git add -- %<CR>", { desc = "Stage file" })
    remap("n", "<Leader>gR", "<Cmd>Git reset -- %<CR>", { desc = "Unstage file" })
    remap("n", "<Leader>gc", "<Cmd>Git commit<CR>", { desc = "Commit" })
    remap("n", "<Leader>gC", "<Cmd>Git commit --amend<CR>", { desc = "Amend commit" })
    remap("n", "<Leader>gd", "<Cmd>Git diff<CR>", { desc = "Diff" })
    remap("n", "<Leader>gD", "<Cmd>Git diff -- %<CR>", { desc = "Diff file" })
    remap("n", "<Leader>gl", "<Cmd>" .. git_log_cmd .. "<CR>", { desc = "Log" })
    remap("n", "<Leader>gL", "<Cmd>" .. git_log_cmd .. " --follow -- %<CR>", { desc = "Log file" })
    remap("n", "<Leader>go", function() MiniDiff.toggle_overlay() end, { desc = "Toggle diff overlay" })

    local ai = require("mini.ai")
    local ts = ai.gen_spec.treesitter
    local fc = ai.gen_spec.function_call
    local pr = ai.gen_spec.pair
    ai.setup({
        n_lines = 500,
        custom_textobjects = {
            a = ts({ a = { "@attribute.outer", "@parameter.outer" }, i = { "@attribute.inner", "@parameter.inner" } }),
            c = ts({ a = "@class.outer", i = "@class.inner" }),
            f = ts({ a = "@function.outer", i = "@function.inner" }),
            o = ts({ a = { "@block.outer", "@conditional.outer", "@loop.outer" }, i = { "@block.inner", "@conditional.inner", "@loop.inner" } }),
            t = { "<([%p%w]-)%f[^<%w][^<>]->.-</%1>", "^<.->().*()</[^/]->$" },
            d = { "%f[%d]%d+" },
            e = {
                { "%u[%l%d]+%f[^%l%d]", "%f[%S][%l%d]+%f[^%l%d]", "%f[%P][%l%d]+%f[^%l%d]", "^[%l%d]+%f[^%l%d]" },
                "^().*()$",
            },
            u = fc(),
            U = fc({ name_pattern = "[%w_]" }),
            ["`"] = { { "```%w*\n().-\n()```", "`()[^`\n]+()`", } },
            ["*"] = pr("*", "*", { type = "greedy" }),
            ["_"] = pr("_", "_", { type = "greedy" }),
        },
    })

    local move = require("nvim-treesitter-textobjects.move")
    for key, query in pairs({ f = "@function.outer", o = { "@conditional.outer", "@loop.outer" } }) do
        remap({ "n", "x", "o" }, "]" .. key, function() move.goto_next_start(query, "textobjects") end)
        remap({ "n", "x", "o" }, "[" .. key, function() move.goto_previous_start(query, "textobjects") end)
        remap({ "n", "x", "o" }, "]" .. key:upper(), function() move.goto_next_end(query, "textobjects") end)
        remap({ "n", "x", "o" }, "[" .. key:upper(), function() move.goto_previous_end(query, "textobjects") end)
    end

    require("mini.diff").setup({
        mappings = { goto_first = "[G", goto_prev = "[g", goto_next = "]g", goto_last = "]G" },
        view = { style = "sign", signs = { add = "█", change = "▒", delete = "" } },
    })

    local surroundings = {}
    for left, right in ("()[]{}<>"):gmatch("(.)(.)") do
        surroundings[left] = { output = { left = left, right = right } }
        surroundings[right] = { output = { left = left .. " ", right = " " .. right } }
    end
    require("mini.surround").setup({
        mappings = { add = "ys", delete = "ds", replace = "cs", find = "", find_left = "", highlight = "", suffix_last = "l", suffix_next = "n" },
        search_method = "cover_or_next",
        custom_surroundings = surroundings,
    })
    remap("x", "s", [[:<C-u>lua MiniSurround.add('visual')<CR>]], { silent = true })
    vim.keymap.del("x", "ys")

    require("flash").setup({ modes = { char = { enabled = false } } })
    local hl = vim.api.nvim_set_hl
    hl(0, "FlashBackdrop", { fg = palette.base04 })
    hl(0, "FlashLabel", { fg = palette.base08, bg = palette.base00, bold = true })
    hl(0, "FlashMatch", { fg = palette.base07, bg = palette.base00 })
    hl(0, "FlashCurrent", { fg = palette.base09, bg = palette.base00 })
    hl(0, "TSDefinitionUsage", { underline = true })
    remap({ "n", "x" }, "<CR>", function()
        local native = vim.bo.buftype == "quickfix" or vim.fn.getcmdwintype() ~= ""
        return native and "<CR>" or "<Cmd>lua require('flash').jump()<CR>"
    end, { expr = true })

    for _, motion in ipairs({ "w", "e", "b", "ge" }) do
        remap({ "n", "o", "x" }, motion, "<Cmd>lua require('spider').motion('" .. motion .. "')<CR>")
    end
    remap("o", "w", function() return has_cursors() and vim.v.operator == "c" and "w" or "<Cmd>lua require('spider').motion('w')<CR>" end, { expr = true })

    local noh = "<Cmd>nohlsearch<CR>"
    for lhs, rhs in pairs({
        ["<A-up>"] = "1Qk1q=",
        ["<A-down>"] = "1Qj1q=",
        ["<A-S-up>"] = "2q=k1q=",
        ["<A-S-down>"] = "2q=j1q=",
        ["<A-left>"] = "1Q[C2Q1q=",
        ["<A-right>"] = "1Q]C2Q1q=",
        ["<Leader>x"] = "2q=]C2Q1q=",
        ["<C-q>"] = "2q=n1q=" .. noh,
    }) do
        remap("n", lhs, rhs)
        remap("x", lhs, "<Esc>" .. rhs)
    end
    remap("n", "<C-n>", function()
        local continue = has_cursors() and vim.fn.searchcount().exact_match == 1
        return (continue and "2q=1Qn1q=" or "2q=*N1Qn1q=") .. noh
    end, { expr = true })
    remap("x", "<C-n>", "*N1Qn1q=" .. noh, { remap = true })
    remap("x", "M", function()
        vim.api.nvim_create_autocmd("CmdlineLeave", { once = true, callback = function() vim.schedule(vim.cmd.nohlsearch) end })
        return "1q=zq/"
    end, { expr = true })
    remap("n", "<Esc>", "<C-c>2q=", { remap = true })

    require("nvim-treesitter-locals").setup({
        lsp = true,
        highlight_definitions = true,
        cross_file = true,
        parsers = true,
        keymaps = {
            smart_rename = "gnr",
            goto_definition = "gnd",
            goto_declaration = "gnD",
            goto_implementation = "gni",
            goto_type_definition = "gnt",
            find_references_xref = "gnx",
            goto_next_usage = "]]",
            goto_previous_usage = "[[",
        },
    })
    local highlight = require("nvim-treesitter-locals.highlight")
    local draw = highlight.highlight_definitions
    highlight.highlight_definitions = function(buf) (has_cursors() and highlight.clear_highlights or draw)(buf) end

    local clue = require("mini.clue")
    clue.setup({
        triggers = vim.tbl_map(function(key) return { mode = { "n", "x" }, keys = key } end,
            { "<Leader>", "g", "z", "[", "]", "'", "`", '"', "<C-w>" }),
        clues = {
            vim.tbl_values(clue.gen_clues),
            { mode = { "n", "x" }, keys = "<Leader>b", desc = "+Buffer" },
            { mode = { "n", "x" }, keys = "<Leader>g", desc = "+Git" },
            { mode = { "n", "x" }, keys = "<Leader>x", desc = "Delete cursor" },
            { mode = { "n", "x" }, keys = "zq", desc = "Cursor at every {motion}" },
            { mode = "n", keys = "gQ", desc = "Restore cursors" },
        },
    })
end)
