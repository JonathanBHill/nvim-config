---@type ChadrcConfig
local M = {}

-- (your Ui/options as usual)
M.ui = M.ui or {}

-- load inlay hints autocmd
require("custom.inlay_hints").setup_autocmd()
require("custom.disable_bacon_ls")
require("custom.diagnostics").setup()

-- Optional: expose a toggle mapping (NvChad-style user mappings)
M.mappings = M.mappings or {}
M.mappings.misc = {
  n = {
    ["<leader>uh"] = {
      function() require("custom.inlay_hints").toggle(0) end,
      "Toggle inlay hints",
    },
  },
}

return M

