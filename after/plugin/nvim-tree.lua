-- disable netrw, recommended by nvim-tree since it replaces it
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

require("nvim-tree").setup({
    sync_root_with_cwd = true,  -- follow :cd, e.g. when switching git worktrees
    view = {
        number = true,          -- absolute line numbers, same as the editor
        relativenumber = true,  -- relative numbers, same as the editor
    },
    filters = {
        git_ignored = false,    -- show gitignored files such as .env (default hides them)
    },
})

vim.keymap.set("n", "<leader>pv", vim.cmd.NvimTreeToggle)
