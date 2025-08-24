-- Robust inlay-hints enabler with debug helpers
local M = {}

local function dbg(msg)
  vim.notify("[inlay] " .. msg, vim.log.levels.INFO)
end

local function supports_inlay(buf)
  for _, c in pairs(vim.lsp.get_clients({ bufnr = buf })) do
    local caps = c.server_capabilities or {}
    if caps.inlayHintProvider then
      return true, c.name
    end
  end
  return false
end

local function enable_for_buf(buf, on)
  -- Try 0.11+ API
  local ok = pcall(function()
    return vim.lsp.inlay_hint.enable(on, { bufnr = buf })
  end)
  if ok then return true end

  -- 0.10 fallbacks
  if type(vim.lsp.inlay_hint) == "function" then
    local ok2 = pcall(vim.lsp.inlay_hint, buf, on)
    if ok2 then return true end
  end
  if vim.lsp.buf and vim.lsp.buf.inlay_hint then
    local ok3 = pcall(vim.lsp.buf.inlay_hint, on)
    if ok3 then return true end
  end
  return false
end

-- Hard refresh: off -> small delay -> on
local function refresh(buf)
  enable_for_buf(buf, false)
  vim.defer_fn(function()
    enable_for_buf(buf, true)
  end, 60)
end

function M.toggle(buf)
  buf = buf or vim.api.nvim_get_current_buf()
  local ok, enabled = pcall(function()
    return vim.lsp.inlay_hint.is_enabled({ bufnr = buf })
  end)
  local target = not (ok and enabled or false)
  dbg("toggle -> " .. tostring(target))
  enable_for_buf(buf, target)
end

function M.setup_autocmd()
  local aug = vim.api.nvim_create_augroup("CustomInlayHintsOnce", { clear = true })
  vim.api.nvim_create_autocmd("LspAttach", {
    group = aug,
    callback = function(args)
      -- Wait for all on_attach hooks/plugins to finish, then enable
      vim.schedule(function()
        local ok = supports_inlay(args.buf)
        if ok then
          -- Make the group VERY visible so we can see it
          pcall(vim.api.nvim_set_hl, 0, "InlayHint", { fg = "#ff00ff", bg = "#2a2a2a", italic = true, nocombine = true })
          local done = enable_for_buf(args.buf, true)
          if not done then
            dbg("enable failed; doing refresh")
            refresh(args.buf)
          end
        else
          dbg("server does not advertise inlayHintProvider")
        end
      end)
    end,
  })
end

-- Commands to inspect state quickly
vim.api.nvim_create_user_command("InlayHintsDebug", function()
  local buf = 0
  local has, owner = supports_inlay(buf)
  local enabled = false
  local ok, val = pcall(function() return vim.lsp.inlay_hint.is_enabled({ bufnr = buf }) end)
  if ok then enabled = val end
  local hints = {}
  local ok_get, ret = pcall(function() return vim.lsp.inlay_hint.get({ bufnr = buf }) end)
  if ok_get and type(ret) == "table" then hints = ret end
  print(("supports=%s owner=%s enabled=%s count=%d"):format(tostring(has), tostring(owner), tostring(enabled), #hints))
end, {})

vim.api.nvim_create_user_command("InlayHintsOn",  function() enable_for_buf(0, true)  end, {})
vim.api.nvim_create_user_command("InlayHintsOff", function() enable_for_buf(0, false) end, {})

return M
