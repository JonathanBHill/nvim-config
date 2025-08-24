-- ~/.config/nvim/after/ftplugin/rust.lua
-- Buffer-scoped options for Rust files only
vim.opt_local.shiftwidth = 4
vim.opt_local.tabstop    = 4
vim.opt_local.expandtab  = true

-- Optional: Bacon mappings (only if the plugin is available)
-- Guard so you don't get E492 if Bacon isn't installed
if vim.fn.exists(":BaconLoad") == 2 then
  local buf = vim.api.nvim_get_current_buf()
  local map = function(lhs, rhs, desc)
    vim.keymap.set("n", lhs, rhs, { buffer = buf, silent = true, desc = desc })
  end

  map("<leader>br", "<Cmd>BaconList<CR>",   "Bacon: Show diagnostics")
  map("<leader>bb", "<Cmd>BaconLoad<CR>",   "Bacon: Start/Reload")
  map("<leader>bk", "<Cmd>BaconUnload<CR>", "Bacon: Stop")
end

