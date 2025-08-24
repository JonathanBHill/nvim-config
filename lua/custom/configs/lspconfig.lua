local nvlsp = require("nvchad.configs.lspconfig")
local on_attach, capabilities = nvlsp.on_attach, nvlsp.capabilities
local lspconfig = require("lspconfig")

require("mason").setup()

require("mason-lspconfig").setup({
  ensure_installed = {
    "bashls",
    -- add others like "lua_ls", "jsonls", ...
  },
  automatic_installation = true,
})

-- Optional extra tools (NOT LSP servers)
require("mason-tool-installer").setup({
  ensure_installed = {
    "bash-language-server",
    "shfmt",
    "shellcheck",         -- For bash inline error printing
    "codelldb",           -- DAP for Rust debugging
  },
  run_on_start = true,
})

local function setup(server, opts)
  opts = opts or {}
  opts.on_attach = opts.on_attach or on_attach
  opts.capabilities = opts.capabilities or capabilities
  lspconfig[server].setup(opts)
end

-- Bash
setup("bashls", {
  filetypes = { "sh", "bash" },
})
