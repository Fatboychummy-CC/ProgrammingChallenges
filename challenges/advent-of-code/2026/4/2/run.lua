local Collection = require "collection"

--- Run the challenge.
---@param input MockReadHandle The input handle.
---@param output MockWriteHandle The output handle.
local function run(input, output)
  local results = Collection.new()

  local line = ""
  for _line in input:lines() do
    line = line .. _line
  end

  local length = #line
  --print(("Line: %q | Length: %d"):format(line, length))
  for klength = 1, length do
    local selected = {}
    local slot = 0
    local found = true
    for char in line:gmatch('.') do
      slot = slot % klength + 1

      if char ~= '?' then
        if selected[slot] and selected[slot] ~= char then
          found = false
          break
        elseif not selected[slot] then
          selected[slot] = char
        end
      end
    end

    if found then
      results:append(klength)
      break
    end
  end

  --require "cc.pretty".pretty_print(results)
  output:write(results:sum())
  output:close()
end

return run