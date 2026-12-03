return {
    -- Switch between / create git worktrees through telescope.
    {
        "polarmutex/git-worktree.nvim",
        version = "^2",
        dependencies = { "nvim-lua/plenary.nvim", "nvim-telescope/telescope.nvim" },
        config = function()
            local Hooks = require("git-worktree.hooks")
            -- After switching, reopen the same file in the new worktree (or the tree root if it doesn't exist there).
            Hooks.register(Hooks.type.SWITCH, Hooks.builtins.update_current_buffer_on_switch)
            require("telescope").load_extension("git_worktree")
        end,
        keys = {
            { "<leader>gw", function() require("telescope").extensions.git_worktree.git_worktree() end, desc = "Switch git worktree" },
            { "<leader>gW", function() require("telescope").extensions.git_worktree.create_git_worktree() end, desc = "Create git worktree" },
        },
    },
}
