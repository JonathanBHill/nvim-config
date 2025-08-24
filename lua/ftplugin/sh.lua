-- lua/ftplugin/sh.lua
vim.opt_local.tabstop = 2
vim.opt_local.shiftwidth = 2
vim.opt_local.expandtab = true
vim.opt_local.commentstring = "# %s"

-- Run formatter manually
vim.keymap.set("n", "<leader>f", function() require("conform").format({ async = true }) end, { buffer = true })

-- If you want to force bash for shebang-less files:
-- vim.bo.filetype = "sh"

