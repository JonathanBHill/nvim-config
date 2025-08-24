-- Force-disable bacon_ls if any plugin defines it
local ok, configs = pcall(require, "lspconfig.configs")
if ok and configs.bacon_ls then
  configs.bacon_ls = nil
end

-- If something still starts it directly, stop it on attach.
vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("KillBaconLS", { clear = true }),
  callback = function(args)
    local client = vim.lsp.get_client_by_id(args.data.client_id)
    if client and client.name == "bacon_ls" then
      client.stop(true)
      vim.schedule(function()
        vim.notify("Stopped unexpected bacon_ls client", vim.log.levels.WARN)
      end)
    end
  end,
})

