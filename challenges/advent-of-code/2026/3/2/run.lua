--- Run the challenge.
---@param input MockReadHandle The input handle.
---@param output MockWriteHandle The output handle.
local function run(input, output)
  local map = {}
  do
    local y = 0
    for line in input:lines() do
      y = y + 1
      local Xs = {}
      map[y] = Xs

      local x = 0
      for char in line:gmatch('.') do
        x = x + 1
        Xs[x] = char == '#'
      end
    end
  end

  local length = #map[1]
  local height = #map


  --- Collects pairs
  local function selectFrom(y, x)
    local t = {}
    local l = 0

    for _y = y, height do
      for _x = x + 1, length do
        if map[_y][_x] then
          l = l + 1
          t[l] = {{y, x}, {_y, _x}}
        end
      end
    end

    return t
  end

  local total = 0
  local function search(y, x)
    if not map[y][x] then return end

    local pairs = selectFrom(y, x)

    for _, pair in ipairs(pairs) do
      local y2, x2 = pair[2][1], pair[2][2]
      local dy, dx = y2 - y, x2 - x
      local y3, x3 = y2 - dx, x2 + dy
      local y4, x4 = y - dx, x + dy

      if map[y3] and map[y3][x3]
      and map[y4] and map[y4][x4] then
        total = total + 1
      end
    end
  end

  for y = 1, height do
    for x = 1, length do
      search(y, x)
    end
  end


  output:writeInt(total)
  output:close()
end

return run