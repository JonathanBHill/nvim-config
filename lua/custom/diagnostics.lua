-- Unified diagnostic UX for all LSPs
local M = {}

-- nice unicode bullets; pick what you like
local signs = {
  Error = " ",
  Warn  = " ",
  Hint  = " ",
  Info  = " ",
}

function M.setup()
  -- sign column icons
  for type, icon in pairs(signs) do
    local hl = "DiagnosticSign" .. type
    vim.fn.sign_define(hl, { text = icon, texthl = hl, numhl = "" })
  end

  -- inline virtual text + underline + signs
  vim.diagnostic.config({
    virtual_text = {
      prefix = "",              -- could use "", "●", or "" to disable
      spacing = 2,
      source = "if_many",        -- show source (e.g. rust-analyzer) when many
      severity = nil,            -- set to vim.diagnostic.severity.ERROR to only show errors
      format = function(diag)
        return diag.message:gsub("\n", " ") -- single-line
      end,
    },
    signs = true,
    underline = true,
    update_in_insert = true,     -- live feedback while typing
    severity_sort = true,
    float = {
      border = "rounded",
      source = "always",
      header = "",
      prefix = "",
    },
  })

  -- Cursor hover → show diagnostic float (non-sticky)
  local aug = vim.api.nvim_create_augroup("CustomDiagnostics", { clear = true })
  vim.api.nvim_create_autocmd({ "CursorHold", "CursorHoldI" }, {
    group = aug,
    callback = function()
      -- show only if there are diagnostics at the cursor
      local diags = vim.diagnostic.get(0, { lnum = vim.api.nvim_win_get_cursor(0)[1] - 1 })
      if #diags > 0 then
        vim.diagnostic.open_float(nil, { focus = false, scope = "cursor" })
      end
    end,
  })
end

-- handy toggles
function M.toggle_virtual_text()
  local cfg = vim.diagnostic.config()
  local cur = (type(cfg.virtual_text) == "table") and true or (cfg.virtual_text == true)
  vim.diagnostic.config({ virtual_text = not cur })
  vim.notify("Diagnostic virtual_text: " .. tostring(not cur))
end

function M.toggle_signs()
  local cfg = vim.diagnostic.config()
  vim.diagnostic.config({
    virtual_text = { spacing = 2, prefix = "●" },
    underline = true,
    update_in_insert = true,  -- <-- live updates as you type
    severity_sort = true,
    signs = not cfg.signs
  })
  vim.notify("Diagnostic signs: " .. tostring(not cfg.signs))
end

return M

