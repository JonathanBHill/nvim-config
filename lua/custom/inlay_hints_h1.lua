-- Make inlay hints readable on any theme
vim.api.nvim_create_autocmd("ColorScheme", {
  group = vim.api.nvim_create_augroup("CustomInlayHintHL", { clear = true }),
  callback = function()
    -- Neovim 0.11 group
    vim.api.nvim_set_hl(0, "InlayHint", { link = "Comment", default = false })
    -- Some plugins/themes still use the old name:
    vim.api.nvim_set_hl(0, "LspInlayHint", { link = "Comment", default = false })
    -- after your colorscheme loads
    vim.api.nvim_set_hl(0, "DiagnosticVirtualTextError", { link = "Error", default = false })
    vim.api.nvim_set_hl(0, "DiagnosticVirtualTextWarn",  { link = "WarningMsg", default = false })
    vim.api.nvim_set_hl(0, "DiagnosticVirtualTextInfo",  { link = "DiagnosticInfo", default = false })
    vim.api.nvim_set_hl(0, "DiagnosticVirtualTextHint",  { link = "DiagnosticHint", default = false })
  end,
})
-- Apply now for the current scheme
vim.api.nvim_exec_autocmds("ColorScheme", {})

