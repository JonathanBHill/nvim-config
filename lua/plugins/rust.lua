-- ~/.config/nvim/lua/plugins/rust.lua
-- Your original spec, now with a robust inlay-hints shim embedded *inside* rustaceanvim.
-- This avoids any external/phantom plugin and prevents "plugin does not exist" errors.

return {
  -- High-level Rust IDE (configures rust-analyzer internally)
  {
    "mrcjkb/rustaceanvim",
    version = "^6",
    lazy = false,
    ft = { "rust" },
    init = function()
      -- == Inlay hint compat shim for Neovim 0.10/0.11 variations ==
      local function inlay_enable(bufnr, enable)
        local ih = vim.lsp.inlay_hint
        if ih and type(ih.enable) == "function" then
          if pcall(ih.enable, bufnr, enable) then return end
          if pcall(ih.enable, { bufnr = bufnr }, enable) then return end
          pcall(ih.enable, enable, { bufnr = bufnr })
          return
        end
        if type(vim.lsp.buf.inlay_hint) == "function" then
          pcall(vim.lsp.buf.inlay_hint, bufnr, enable)
        end
      end

      local function inlay_is_enabled(bufnr)
        local ih = vim.lsp.inlay_hint
        if ih and type(ih.is_enabled) == "function" then
          local ok, val = pcall(ih.is_enabled, bufnr)
          if ok and type(val) == "boolean" then return val end
          ok, val = pcall(ih.is_enabled, { bufnr = bufnr })
          if ok and type(val) == "boolean" then return val end
        end
        return false
      end

      local function set_hint_highlight()
        local ok_get, existing = pcall(vim.api.nvim_get_hl, 0, { name = "LspInlayHint", link = false })
        if ok_get and (existing and (existing.fg or existing.bg or existing.link)) then return end
        pcall(vim.api.nvim_set_hl, 0, "LspInlayHint", { link = "Comment" })
      end

      vim.g.rustaceanvim = {
        server = {
          on_attach = function(_, bufnr)
            set_hint_highlight()
            if not inlay_is_enabled(bufnr) then
              inlay_enable(bufnr, true)
            end
            -- Buffer-local toggle for Rust only
            vim.keymap.set("n", "<leader>uh", function()
              inlay_enable(bufnr, not inlay_is_enabled(bufnr))
            end, { buffer = bufnr, desc = "Toggle inlay hints (Rust)" })
          end,
          settings = {
            ["rust-analyzer"] = {
              inlayHints = {
                enable = true,
                parameterHints = { enable = true },
                typeHints       = { enable = true },
                chainingHints   = { enable = true },
                closingBraceHints = { enable = true },
                lifetimeElisionHints = { enable = "always" },
              },
              -- checkOnSave = { command = "clippy" },
              checkOnSave = true,
            },
          },
        },
        -- Rely on native hints; avoid rustaceanvim's legacy overlay to prevent duplication
        tools = { inlay_hints = { auto = false } },
      }
    end,
  },

  {
    "saecki/crates.nvim",
    ft = { "toml" },
    dependencies = { "nvim-lua/plenary.nvim", "hrsh7th/nvim-cmp" },
    config = function()
      require("crates").setup({
        completion = { cmp = { enabled = true } },
      })
    end,
  },

  -- Surface bacon results in a small quickfix UI (optional)
  { "Canop/nvim-bacon", ft = { "rust" } },

  -- Extra filetype goodies (optional)
  {
    "rust-lang/rust.vim",
    ft = { "rust" },
    init = function()
      vim.g.rustfmt_autosave = 1
    end,
  },
}

