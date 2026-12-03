return {
    -- Highlight other instances of the word under the cursor.
    -- Uses LSP references when a server is attached, then treesitter, then plain word matching.
    {
        "RRethy/vim-illuminate",
        event = { "BufReadPost", "BufNewFile" },
        config = function()
            local illuminate = require("illuminate")
            illuminate.configure({
                providers = { "lsp", "treesitter", "regex" },
                delay = 100,
                filetypes_denylist = { "NvimTree", "fugitive", "undotree", "lazy", "mason", "TelescopePrompt" },
            })
            vim.keymap.set("n", "]r", function() illuminate.goto_next_reference(true) end, { desc = "Next reference of word" })
            vim.keymap.set("n", "[r", function() illuminate.goto_prev_reference(true) end, { desc = "Previous reference of word" })
        end,
    },

    -- Smooth scrolling. Animates any view change in the same file:
    -- <C-f>/<C-b>/<C-d>/<C-u>, gg/G, n/N, *, <C-o>, LSP jumps, etc.
    {
        "folke/snacks.nvim",
        priority = 1000,
        lazy = false,
        opts = {
            scroll = {
                enabled = true,
                animate = {
                    duration = { step = 10, total = 150 },
                    easing = "linear",
                },
            },
        },
        keys = {
            {
                "<leader>ts",
                function()
                    if Snacks.scroll.enabled then Snacks.scroll.disable() else Snacks.scroll.enable() end
                end,
                desc = "Toggle smooth scrolling",
            },
        },
    },

    -- Pin the enclosing function/struct/enum/impl to the top of the window.
    {
        "nvim-treesitter/nvim-treesitter-context",
        event = { "BufReadPost", "BufNewFile" },
        opts = {
            max_lines = 4,            -- never take more than 4 lines of the window
            multiline_threshold = 1,  -- show each enclosing scope as a single line
            trim_scope = "outer",     -- when too deep, drop the outermost scopes first
        },
        keys = {
            -- Plain <C-f> leaves the cursor on the top line of the window, where the context
            -- would cover it, so the context hides itself. Instead, land the cursor on the
            -- first line below the context. Without context this matches plain <C-f>.
            {
                "<C-f>",
                function()
                    local win = vim.api.nvim_get_current_win()
                    vim.cmd("normal! " .. vim.v.count1 .. vim.keycode("<C-f>"))
                    local top, last = vim.fn.line("w0"), vim.fn.line("$")
                    local max = require("treesitter-context.config").max_lines
                    -- Give the context room to compute, then park the cursor right under it.
                    vim.api.nvim_win_set_cursor(win, { math.min(top + max, last), 0 })
                    local ok, ranges = pcall(require("treesitter-context.context").get, win)
                    local height = 0
                    local util = require("treesitter-context.util")
                    for _, r in ipairs(ok and ranges or {}) do height = height + util.get_range_height(r) end
                    vim.api.nvim_win_set_cursor(win, { math.min(top + math.min(height, max), last), 0 })
                    vim.cmd("normal! ^")
                end,
                desc = "Page down, keeping the cursor below the sticky context",
            },
            { "[C", function() require("treesitter-context").go_to_context(vim.v.count1) end, desc = "Jump to enclosing context" },
            { "<leader>tc", "<cmd>TSContext toggle<CR>", desc = "Toggle sticky context" },
        },
    },
}
