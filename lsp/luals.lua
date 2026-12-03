return {
    cmd = { 'lua-language-server' },  -- the executable to start the server
    filetypes = { 'lua' },            -- which filetypes this server handles
    root_markers = { '.luarc.json', '.luarc.jsonc', '.git' }, -- how to detect project root
    settings = {
        Lua = {
            runtime = { version = 'LuaJIT' },
            diagnostics = {
                globals = { 'vim', 'Snacks' },
            },
            workspace = {
                checkThirdParty = false,
                -- Make the server aware of Neovim runtime files
                library = { vim.env.VIMRUNTIME },
            },
            hint = { enable = true },  -- send inlay hints (toggle with <leader>th)
        },
    },
}
