-- Toggle LSP inlay hints (inferred types, parameter names) for the current buffer.
-- Works with servers that support them: rust-analyzer, lua-language-server.
-- pyright does not send inlay hints (basedpyright does).
vim.keymap.set("n", "<leader>th", function()
    local enabled = vim.lsp.inlay_hint.is_enabled({ bufnr = 0 })
    vim.lsp.inlay_hint.enable(not enabled, { bufnr = 0 })
    vim.notify("Inlay hints " .. (enabled and "off" or "on"))
end, { desc = "Toggle inlay hints" })
