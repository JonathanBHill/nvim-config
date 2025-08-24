-- Generic LSP setup shared by all languages
local nvlsp_ok, nvlsp = pcall(require, "nvchad.configs.lspconfig")
if nvlsp_ok then nvlsp.defaults() end

-- your cmp capabilities/handlers/keymaps can live here if you keep them generic
vim.diagnostic.config({
  virtual_text = { spacing = 2, prefix = "●" },
  signs = true,
  underline = true,
  update_in_insert = true,
  severity_sort = true,
})

-- Load language-specific LSPs
pcall(require, "configs.lsp.rust")
-- (later you can add: pcall(require, "configs.lsp.python"), etc.)

