require("nvchad.mappings")
require("custom.inlay_hints").setup_autocmd()

vim.o.timeout = true
vim.o.timeoutlen = 500

local map = vim.keymap.set
map("n", "<leader>/", "gcc", { remap = true, desc = "Toggle comment line" })
map("v", "<leader>/", "gc",  { remap = true, desc = "Toggle comment selection" })
-- Remove it entirely (run after it’s defined)
vim.keymap.del("n", "<leader>b")

-- Or remap it to something non-conflicting
map("n", "<leader>be", "<Cmd>enew<CR>", { desc = "New buffer" })
-- map("n", "<leader>bn", "<Cmd>bnext<CR>", "Next buffer")
-- map("n", "<leader>bp", "<Cmd>bprevious<CR>", "Prev buffer")
-- pcall(vim.keymap.del, "n", "<Tab>")
-- pcall(vim.keymap.del, "n", "<S-Tab>")
vim.keymap.del("n", "<Tab>")
map("n", "<leader><Tab>",    "<Cmd>bnext<CR>",     { desc = "Next buffer" })
map("n", "<leader><S-Tab>",  "<Cmd>bprevious<CR>", { desc = "Prev buffer" })

vim.keymap.set("n", "<leader>uh", function()
  require("custom.inlay_hints").toggle(0)
end, { desc = "Toggle inlay hints" })
