local api = vim.api
local search = require("math_symbols.search").search
local ns = api.nvim_create_namespace("math_symbols")
local active = false
local M = {}

local function fit(text, width)
  while vim.fn.strdisplaywidth(text) > width do
    text = vim.fn.strcharpart(text, 0, vim.fn.strchars(text) - 1)
  end
  return text
end

function M.open(opts)
  if active or not vim.bo.modifiable then return end
  local origin, target = api.nvim_get_current_win(), api.nvim_get_current_buf()
  local pos = api.nvim_win_get_cursor(origin)
  local inserting = api.nvim_get_mode().mode:sub(1, 1) == "i"
  local width = math.min(opts.width, vim.o.columns - 2)
  local height = math.min(opts.height, vim.o.lines - vim.o.cmdheight - 3)
  if width < 4 or height < 3 then return end

  local buf = api.nvim_create_buf(false, true)
  vim.bo[buf].bufhidden = "wipe"
  vim.b[buf].completion = false
  if vim.fn.exists("+autocomplete") == 1 then vim.bo[buf].autocomplete = false end
  local win = api.nvim_open_win(buf, true, {
    relative = "editor", style = "minimal", border = opts.border,
    row = math.floor((vim.o.lines - height - 2) / 2),
    col = math.floor((vim.o.columns - width - 2) / 2),
    width = width, height = height,
  })
  active = true
  vim.wo[win].wrap = false
  vim.wo[win].sidescrolloff = 0
  local group = api.nvim_create_augroup("MathSymbolsPicker", { clear = true })
  local results, selected, first, previous = {}, 1, 1, nil
  local visible = height - 2

  local function update_results()
    local lines = api.nvim_buf_get_lines(buf, 0, -1, false)
    local query = table.concat(lines, " ")
    if #lines > 1 then
      api.nvim_buf_set_lines(buf, 0, -1, false, { query })
      api.nvim_win_set_cursor(win, { 1, #query })
    end
    if query ~= previous then
      results, selected, first, previous = search(query), 1, 1, query
    end
  end

  local function render()
    first = math.max(1, math.min(first, selected), selected - visible + 1)
    local rows = {}
    for i = first, first + visible - 1 do
      local entry = results[i]
      local row = ""
      if entry then
        local prefix = (i == selected and "› " or "  ") .. entry.symbol
        prefix = prefix .. string.rep(" ", math.max(1, 6 - vim.fn.strdisplaywidth(prefix)))
        local available = width - vim.fn.strdisplaywidth(prefix)
        local category = entry.category
        if available < #category + 5 then category = "" end
        local name = fit(entry.name, math.max(0, available - #category - 1))
        row = prefix .. name .. string.rep(" ", math.max(0, available - vim.fn.strdisplaywidth(name) - #category)) .. category
      end
      rows[#rows + 1] = { { row, i == selected and "PmenuSel" or "NormalFloat" } }
    end
    rows[#rows + 1] = { { (" %d %s"):format(#results, #results == 1 and "match" or "matches"), "Comment" } }
    api.nvim_buf_clear_namespace(buf, ns, 0, -1)
    api.nvim_buf_set_extmark(buf, ns, 0, 0, {
      virt_text = { { "Search: ", "Title" } }, virt_text_pos = "inline", virt_lines = rows,
    })
  end

  local function refresh()
    update_results()
    render()
  end

  local function close(accept)
    if not active then return end
    active = false
    api.nvim_del_augroup_by_id(group)
    if not inserting then vim.cmd.stopinsert() end
    if api.nvim_win_is_valid(win) then api.nvim_win_close(win, true) end
    if api.nvim_buf_is_valid(buf) then api.nvim_buf_delete(buf, { force = true }) end
    if not api.nvim_win_is_valid(origin) or api.nvim_win_get_buf(origin) ~= target then return end
    api.nvim_set_current_win(origin)
    local row, col = pos[1], pos[2]
    local line = api.nvim_buf_get_lines(target, row - 1, row, false)[1]
    if not line then return end
    col = math.min(col, #line)
    if accept and results[selected] and vim.bo[target].modifiable then
      local symbol = results[selected].symbol
      api.nvim_buf_set_text(target, row - 1, col, row - 1, col, { symbol })
      if inserting then col = col + #symbol end
      line = api.nvim_buf_get_lines(target, row - 1, row, false)[1]
    end
    api.nvim_win_set_cursor(origin, { row, col })
    if inserting then vim.cmd(col == #line and "startinsert!" or "startinsert") end
  end

  local function map(keys, callback)
    for _, key in ipairs(keys) do
      vim.keymap.set({ "i", "n" }, key, callback, { buffer = buf, silent = true, nowait = true })
    end
  end
  local function move(delta)
    update_results()
    selected = math.max(1, math.min(#results, selected + delta))
    render()
  end
  map({ "<C-n>", "<Down>" }, function() move(1) end)
  map({ "<C-p>", "<Up>" }, function() move(-1) end)
  map({ "<C-u>" }, function() api.nvim_buf_set_lines(buf, 0, -1, false, { "" }); refresh() end)
  map({ "<CR>" }, function() update_results(); close(true) end)
  map({ "<Esc>", "<C-c>" }, function() close(false) end)
  api.nvim_create_autocmd({ "TextChanged", "TextChangedI", "TextChangedP" }, {
    group = group, buffer = buf, callback = refresh,
  })
  api.nvim_create_autocmd("WinClosed", {
    group = group, pattern = tostring(win), once = true, callback = function()
      active = false
      api.nvim_del_augroup_by_id(group)
    end,
  })
  refresh()
  vim.cmd.startinsert()
end

return M
