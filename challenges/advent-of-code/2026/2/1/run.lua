--- Run the challenge.
---@param input MockReadHandle The input handle.
---@param output MockWriteHandle The output handle.
local function run(input, output)
  local distFromTo = {
    r = {
      r = 6,
      o = 1,
      y = 2,
      g = 3,
      b = 4,
      v = 5,
    },
    o = {
      o = 6,
      y = 1,
      g = 2,
      b = 3,
      v = 4,
      r = 5,
    },
    y = {
      y = 6,
      g = 1,
      b = 2,
      v = 3,
      r = 4,
      o = 5,
    },
    g = {
      g = 6,
      b = 1,
      v = 2,
      r = 3,
      o = 4,
      y = 5,
    },
    b = {
      b = 6,
      v = 1,
      r = 2,
      o = 3,
      y = 4,
      g = 5,
    },
    v = {
      v = 6,
      r = 1,
      o = 2,
      y = 3,
      g = 4,
      b = 5,
    },
  }


  local program = input:readLine()
  if not program then error("No program!") end

  local current = 'r'
  local distance = 0

  for target in program:gmatch "." do
    distance = distance + distFromTo[current][target]
    current = target
  end

  output:writeInt(distance)
  output:close()
end

return run