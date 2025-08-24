-- lua/ftdetect/zsh.lua
vim.filetype.add({
  extension = { zsh = "zsh" },
  filename = { zshrc = "zsh", zprofile = "zsh", zlogin = "zsh" },
  pattern = { [".*%.zsh"] = "zsh" },
})

