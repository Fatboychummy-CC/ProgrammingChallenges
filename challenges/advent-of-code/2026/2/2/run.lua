--- Run the challenge.
---@param input MockReadHandle The input handle.
---@param output MockWriteHandle The output handle.
local function run(input, output)
  local program = input:readLine()
  if not program then error("No program!") end

  local chars = {
    r = 0, o = 0, y = 0, g = 0, b = 0, v = 0
  }
  for char in program:gmatch "." do
    chars[char] = chars[char] + 1
  end

  local order = {'r', 'v', 'b', 'g', 'y', 'o'}
  local distance = 0
  local current = 'r'
  local currentN = 1
  local function getNext()
    local subtract = 0
    repeat
      subtract = subtract + 1
      currentN = currentN + 1
      current = order[currentN]
    until currentN > 6 or chars[order[currentN]] > 0

    if currentN <= 6 then
      distance = distance - subtract
    end
  end

  repeat
    distance = distance + chars[current] * 6

    getNext()
  until not current

  output:writeInt(distance)
  output:close()
end

return run