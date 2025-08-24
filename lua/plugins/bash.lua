-- ~/.config/nvim/lua/plugins/bash.lua
-- Minimal, Rust-safe Bash/Zsh LSP using native vim.lsp.start(), plus optional nvim-lint.
-- This avoids any lspconfig/Lazy spec conflicts and keeps Rust/Python untouched.

-- Start bash-language-server only for shell buffers
local aug = vim.api.nvim_create_augroup("BashLSMinimal", { clear = true })

vim.api.nvim_create_autocmd("FileType", {
  group = aug,
  pattern = { "sh", "bash", "zsh" },
  callback = function(args)
    -- Skip if already attached
    for _, c in pairs(vim.lsp.get_clients({ bufnr = args.buf })) do
      if c.name == "bashls" then return end
    end
    if vim.fn.executable("bash-language-server") == 0 then return end

    vim.lsp.start({
      name = "bashls",
      cmd = { "bash-language-server", "start" },
      filetypes = { "sh", "bash", "zsh" },
      root_dir = vim.fs.dirname(vim.fs.find({ ".git", ".bashrc", ".bash_profile" }, { upward = true })[1]),
      -- Ensure diagnostics via ShellCheck if available
      settings = {
        bashIde = {
          includeAllWorkspaceSymbols = true,
          shellcheckPath = "shellcheck",
          shellcheckArguments = { "--external-sources" }, -- optional; remove if noisy
        },
      },
    })
  end,
})

return {
  -- Optional: Lint with ShellCheck via nvim-lint (guarantees diagnostics even if LSP skips)
  {
    "mfussenegger/nvim-lint",
    ft = { "sh", "bash", "zsh" },
    config = function()
      local ok, lint = pcall(require, "lint")
      if not ok then return end
      lint.linters_by_ft = lint.linters_by_ft or {}
      lint.linters_by_ft.sh = { "shellcheck" }
      lint.linters_by_ft.bash = { "shellcheck" }
      lint.linters_by_ft.zsh = { "shellcheck" }
      local aug2 = vim.api.nvim_create_augroup("LintBash", { clear = true })
      vim.api.nvim_create_autocmd({ "BufWritePost", "InsertLeave" }, {
        group = aug2,
        callback = function() require("lint").try_lint() end,
      })
    end,
  },
}

