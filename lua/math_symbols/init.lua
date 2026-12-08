local M = {}
local defaults = { width = 56, height = 12, border = "single" }
local window, mapped = defaults, nil

function M.open()
  require("math_symbols.picker").open(window)
end

function M.setup(opts)
  opts = opts or {}
  window = vim.tbl_extend("force", defaults, opts.window or {})
  if mapped then
    for _, mode in ipairs({ "n", "i" }) do
      if vim.fn.maparg(mapped, mode, false, true).callback == M.open then
        vim.keymap.del(mode, mapped)
      end
    end
  end
  mapped = opts.keymap
  if mapped == nil then mapped = "<C-g>m" end
  vim.api.nvim_create_user_command("MathSymbols", M.open, { force = true })
  if mapped then
    vim.keymap.set({ "n", "i" }, mapped, M.open, { desc = "Search math symbols", silent = true })
  end
end

return M
