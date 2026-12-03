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

  local total = 0
  local function search(searchSize)
    for y = 1, height do
      for x = 1, length do
        if map[y][x]
        and map[y][x + searchSize]
        and map[y + searchSize] and map[y + searchSize][x]
        and map[y + searchSize] and map[y + searchSize][x + searchSize] then
          total = total + 1
        end
      end
    end
  end

  for size = 1, math.min(length, height) do
    search(size)
  end


  output:writeInt(total)
  output:close()
end

return run