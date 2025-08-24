-- ~/.config/nvim/lua/configs/lsp/rust.lua
local ok_lsp, lspconfig = pcall(require, "lspconfig")
if not ok_lsp then return end

local util = require("lspconfig.util")
local on_attach = (pcall(require, "nvchad.configs.lspconfig") and require("nvchad.configs.lspconfig").on_attach) or nil
local capabilities = (pcall(require, "nvchad.configs.lspconfig") and require("nvchad.configs.lspconfig").capabilities) or nil

-- 1) bacon-ls owns diagnostics (instant cargo/clippy feedback)
lspconfig.bacon_ls.setup({
  on_attach = on_attach,
  capabilities = capabilities,
  root_dir = util.root_pattern("Cargo.toml", ".git"),
  init_options = {
    updateOnSave = true,
    updateOnSaveWaitMillis = 750,
    validateBaconPreferences = true,
    createBaconPreferencesFile = true,
    runBaconInBackground = true,
  },
})

-- 2) rust-analyzer fallback:
-- If you turn OFF rustaceanvim, uncomment this to get RA via lspconfig.
-- Keep diagnostics off to avoid overlapping with bacon-ls.
-- lspconfig.rust_analyzer.setup({
--   on_attach = on_attach,
--   capabilities = capabilities,
--   root_dir = util.root_pattern("Cargo.toml", ".git"),
--   settings = {
--     ["rust-analyzer"] = {
--       diagnostics = { enable = false },
--       checkOnSave = { enable = false },
--     },
--   },
-- })

