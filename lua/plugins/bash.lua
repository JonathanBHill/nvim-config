-- lua/plugins/bash.lua
-- Minimal Bash/Zsh LSP via native client; no lspconfig, no global changes.

local aug = vim.api.nvim_create_augroup("BashLSMinimal", { clear = true })

vim.api.nvim_create_autocmd("FileType", {
  group = aug,
  pattern = { "sh", "bash", "zsh" },
  callback = function(args)
    -- Per-buffer diagnostics so messages actually show
    pcall(vim.diagnostic.config, {
      virtual_text = true,
      signs = true,
      underline = true,
      update_in_insert = false,
      severity_sort = true,
    }, args.buf)

    -- Skip if bashls already attached
    for _, c in ipairs(vim.lsp.get_clients({ bufnr = args.buf })) do
      if c.name == "bashls" then return end
    end
    if vim.fn.executable("bash-language-server") == 0 then return end

    -- Find a sensible project root (fallback to CWD)
    local found = vim.fs.find({ ".git" }, {
      path = vim.api.nvim_buf_get_name(args.buf),
      upward = true,
      stop = vim.loop.os_homedir(),
    })[1]
    local root = found and vim.fs.dirname(found) or vim.loop.cwd()

    vim.lsp.start({
      name = "bashls",
      cmd = { "bash-language-server", "start" },
      filetypes = { "sh", "bash", "zsh" },
      root_dir = root,
      settings = {
        bashIde = {
          includeAllWorkspaceSymbols = true,
          shellcheckPath = "shellcheck", -- ensure `shellcheck` is on PATH
        },
      },
    })

    -- Handy buffer-local diagnostic mappings
    local map = function(lhs, rhs, desc)
      vim.keymap.set("n", lhs, rhs, { buffer = args.buf, desc = desc })
    end
    map("[d", vim.diagnostic.goto_prev, "Prev diagnostic")
    map("]d", vim.diagnostic.goto_next, "Next diagnostic")
    map("<leader>e", vim.diagnostic.open_float, "Line diagnostics")
  end,
})

return {}

