--- Run the challenge.
---@param input MockReadHandle The input handle.
---@param output MockWriteHandle The output handle.
local function run(input, output)
  local t = {}
  local st = {}
  local l = 0

  while true do
    local value = input:readNumber()

    if not value then break end

    t[value] = (t[value] or 0) + 1
  end

  for value in pairs(t) do
    l = l + 1
    st[l] = value
  end
  table.sort(st, function(a, b)
    return t[a] > t[b]
  end)


  output:writeInt(st[1] * st[2] * st[3])

  output:close()
end

return run