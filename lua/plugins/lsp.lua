return {
  { "williamboman/mason.nvim", build = ":MasonUpdate", config = true },
  {
    "williamboman/mason-lspconfig.nvim",
    dependencies = { "williamboman/mason.nvim" },
    config = function()
      require("mason-lspconfig").setup({
        ensure_installed = { "lua_ls", "rust_analyzer" }, -- ok to include RA here
        -- ensure_installed = { "lua_ls", "bacon-ls", "rust_analyzer" }, -- ok to include RA here
        automatic_installation = true,
      })
    end,
  },
}

