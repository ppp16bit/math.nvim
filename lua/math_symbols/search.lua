local catalog = require("math_symbols.symbols")
local index = {}

local function field(text)
  local words, initials = {}, {}
  text = text:lower()
  for word in text:gmatch("%w+") do
    words[#words + 1] = word
    initials[#initials + 1] = word:sub(1, 1)
  end
  return { text = text, words = words, initials = table.concat(initials) }
end

for i, entry in ipairs(catalog) do
  local fields = { field(entry.name) }
  for _, alias in ipairs(entry.aliases) do
    fields[#fields + 1] = field(alias)
  end
  index[i] = fields
end

local function rank(f, q, exact, initial_only)
  if f.text == q then return exact end
  if f.text:sub(1, #q) == q then return 4 end
  if f.initials:sub(1, #q) == q then return 5 end
  for _, word in ipairs(f.words) do
    if word:sub(1, #q) == q then return 6 end
  end
  if initial_only then return 10 end
  if f.text:find(q, 1, true) then return 7 end
  local pos = 0
  for i = 1, #q do
    pos = f.text:find(q:sub(i, i), pos + 1, true)
    if not pos then return 10 end
  end
  return 8
end

local M = {}
function M.search(query)
  query = query:match("^%s*(.-)%s*$")
  local q, buckets, results = query:lower(), {}, {}
  local initial_only = q:match("^%a$") ~= nil
  for i, entry in ipairs(catalog) do
    local score = 10
    if query == "" or entry.symbol == query then
      score = 1
    else
      for j, f in ipairs(index[i]) do
        score = math.min(score, rank(f, q, j == 1 and 3 or 2, initial_only))
      end
      if not initial_only and entry.category:lower():find(q, 1, true) then score = math.min(score, 9) end
    end
    if score <= 9 then
      buckets[score] = buckets[score] or {}
      table.insert(buckets[score], entry)
    end
  end
  for i = 1, 9 do
    for _, entry in ipairs(buckets[i] or {}) do results[#results + 1] = entry end
  end
  return results
end
return M
