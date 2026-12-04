
local min, max = math.min, math.max
local floor, ceil = math.floor, math.ceil
local abs = math.abs
local pack = table.pack



--- Collection object with a bunch of additional array methods.
---@generic T
---@class Collection<T>
---@field first integer Pointer to the first value of the array.
---@field last integer Pointer to the last value of the array.
---@field length integer The actual length of the array, for cleanup and other operations.
---@field private _proxy T[] The proxy table for using __index/__newindex
local Collection = {}

---@alias Collection.FilterFunction fun(value: any): boolean


--- Create a new collection.
---@generic T
---@param ta T[]? The object to convert into a collection, if any.
---@return Collection<T>
local function new(ta)
  ta = ta or {}
  local t = {
    first = 1,
    last = #ta,
    length = #ta,
    _proxy = ta
  }

  return setmetatable(t, Collection)
end
Collection.new = new
Collection.__call = new



function Collection:__index(i)
  if type(i) ~= "number" then
    return Collection[i]
  end

  if self.first + i - 1 > self.last or i <= 0 then
    return nil
  end

  return self._proxy[self.first + i - 1]
end



function Collection:__newindex(i, v)
  if type(i) ~= "number" then error("YOU MAY NOT DO THAT", 2) end

  local pos = self.first + i - 1

  if pos > self.last + 1 or i <= 0 then
    error(("Array index out of bounds. Expected within (1, %d), got %d"):format(i, #self + 1, i))
  end

  if pos == self.last + 1 then
    -- Insertion!
    self.last = self.last + 1
    self.length = max(self.length, self.last)
  end
  self._proxy[pos] = v
end



function Collection:__len()
  return max(0, self.last - self.first + 1)
end



function Collection:__eq(other)
  local l1, l2 = #self, #other
  if l1 ~= l2 then return false end

  for i = 1, l1 do
    if self[i] ~= other[i] then
      return false
    end
  end

  return true
end


--[[ -- TODO: Check lua metamethod handling (does 3 + Collection call `func(3, Collection)` or `func(Collection, 3)`?)
function Collection:__add(other)
  local proxy = self._proxy
  for i = self.first, self.last do
    proxy[i] = proxy[i] + other
  end
end
]]



--- Wipes all data out of the array portion.
---@return self self
function Collection:wipe()
  self._proxy = {}
  self.first = 1
  self.last = 0
  self.length = 0

  return self
end



--- Cleans all extra data out of the array.
---@return self self
function Collection:clean()
  local keep = self:subset(1, #self)

  self:wipe()
  for i = 1, #keep do
    self[i] = keep[i]
  end

  return self
end



--- Shifts the first pointer forward by n positions. Effectively shifts all elements back by 1.
--- If the first pointer overruns the last pointer, clears the array since it is considered empty.
---@param n integer The amount to move.
---@param noClear boolean? If provided and the first pointer overruns the last pointer, the array will not be cleared.
---@return self self
function Collection:shift(n, noClear)
  self.first = self.first + n
  if self.first > self.last and not noClear then
    self:wipe()
  end

  return self
end



--- Shifts everything in the array forward a set amount (to the right)
---
--- Mainly for internal use.
---@return self self
function Collection:_shift(n)
  local proxy = self._proxy
  for i = self.last, self.first, -1 do
    proxy[i + n] = proxy[i]
  end

  self.first = self.first + n
  self.last = self.last + n
  self.length = max(self.length, self.last)

  return self
end



--- Shifts the last pointer towards the front by n positions, removing items as it does so.
---@param n integer The amount to move.
---@param noRemove boolean? If provided, does not remove items as it is shifting back.
---@return self self
function Collection:shiftBack(n, noRemove)
  self.last = self.last - n
  if not noRemove then
    local proxy = self._proxy
    for i = self.length, self.last + 1, -1 do
      proxy[i] = nil
    end
    self.length = self.last
  end

  return self
end



--- Remove and return the first n elements, as a collection.
---@param n integer The amount of values to remove.
---@return Collection
function Collection:pull(n)
  local t = {}
  local proxy = self._proxy
  n = min(#self, n)

  for i = 1, n do
    t[i] = proxy[self.first + i]
  end

  self:shift(n)

  return new(t)
end



--- Peeks at the first n elements, as a collection.
---@param n integer The amount of values to peek at.
---@return Collection
function Collection:peek(n)
  local t = {}
  local proxy = self._proxy
  n = min(#self, n)

  for i = 1, n do
    t[i] = proxy[self.first + i]
  end

  return new(t)
end



--- Remove and return the last n elements, as a collection.
---@param n integer The amount of values to remove.
---@return Collection
function Collection:pullBack(n)
  local t = {}
  local proxy = self._proxy
  n = min(#self, n)

  for i = 1, n do
    t[i] = proxy[self.last - n + i]
  end

  self:shiftBack(n)

  return new(t)
end



--- Peek at and return the last n elements, as a collection.
---@param n integer The amount of values to remove.
---@return Collection
function Collection:peekBack(n)
  local t = {}
  local proxy = self._proxy
  n = min(#self, n)

  for i = 1, n do
    t[i] = proxy[self.last - n + i]
  end

  return new(t)
end



--- Creates a collection from a subset of values in the array.
---@param first integer The starting position.
---@param last integer The end position.
---@return Collection
function Collection:subset(first, last)
  local t = {}
  local len = 0
  local proxy = self._proxy
  first = max(first, 1)
  last = min(last, #self)

  for i = first, last do
    len = len + 1
    t[len] = proxy[self.first + i - 1]
  end

  return new(t)
end



--- Creates a copy of this collection.
---@return Collection
function Collection:copy()
  return self:subset(1, #self)
end



--- Sums the values in the array.
---@return number sum
function Collection:sum()
  local sum = 0
  local proxy = self._proxy

  for i = self.first, self.last do
    sum = sum + proxy[i]
  end

  return sum
end



--- Multiplies the values in the array.
---@return number multiplied
function Collection:multiply()
  local sum = 1
  local proxy = self._proxy

  for i = self.first, self.last do
    sum = sum * proxy[i]
  end

  return sum
end



--- Returns the smallest value in the array.
---@return number smallest
function Collection:min()
  local low = math.huge
  local proxy = self._proxy

  for i = self.first, self.last do
    low = min(low, proxy[i])
  end

  return low
end



--- Returns the largest value in the array.
---@return number largest
function Collection:max()
  local high = -math.huge
  local proxy = self._proxy

  for i = self.first, self.last do
    high = max(high, proxy[i])
  end

  return high
end



--- Returns the index of the lowest value in the array.
---@return integer index
function Collection:minIndex()
  local low = math.huge
  local idx = -1
  local proxy = self._proxy

  for i = self.first, self.last do
    if low > proxy[i] then
      low = proxy[i]
      idx = i
    end
  end

  return idx
end



--- Returns the index of the largest value in the array.
---@return integer index
function Collection:maxIndex()
  local high = -math.huge
  local idx = -1
  local proxy = self._proxy

  for i = self.first, self.last do
    if high < proxy[i] then
      high = proxy[i]
      idx = i
    end
  end

  return idx
end



--- Get the arithmetic mean.
---@return number mean
function Collection:mean()
  return self:sum() / #self
end
Collection.average = Collection.mean



--- Get the median.
---@return number median
function Collection:median()
  local copy = self:copy()
  copy:sort()

  local len = #copy
  local midpointA = floor(len / 2)
  local midpointB = ceil(len / 2)

  return (midpointA + midpointB) / 2
end



--- Gets the mode. May be multiple values returned!
---@return number ... yorple
function Collection:mode()

end



--- Gets a map of values to occurrence counts.
---@return table<any, integer>
function Collection:frequencies()
  local map = {}
  local proxy = self._proxy

  for i = self.first, self.last do
    local n = proxy[i]
    map[n] = (map[n] or 0) + 1
  end

  return map
end



--- Collects a cumulative sum of all items.
---@return Collection<number>
function Collection:cumSum()
  local sums = {}
  local proxy = self._proxy

  local sum = 0
  local n = 0
  for i = self.first, self.last do
    sum = sum + proxy[i]
    n = n + 1
    sums[n] = sum
  end

  return new(sums)
end



--- Collects a cumulative product of all items.
---@return Collection<number>
function Collection:cumProd()
  local prods = {}
  local proxy = self._proxy

  local prod = 1
  local n = 0
  for i = self.first, self.last do
    prod = prod * proxy[i]
    n = n + 1
    prods[n] = prod
  end

  return new(prods)
end



--- Get the difference between the minimum and maximum value.
---@return number difference
function Collection:range()
  return self:max() - self:min()
end



local function gcd(a, b)
  while b ~= 0 do
    b, a = a % b, b
  end
  return a
end



--- Determine the greatest common divisor of all values.
---@return integer GCD
function Collection:gcd()
  local result = self[1]
  for i = 2, #self do
    result = gcd(result, self[i])
    if result == 1 then return 1 end
  end

  return result
end



local function lcm(a, b)
  if a == 0 or b == 0 then
    return 0
  end

  a, b = abs(a), abs(b)
  return floor(a / gcd(a, b)) * b
end



--- Determine the lowest common multiple of all values.
---@return integer LCM
function Collection:lcm()
  local result = self[1]
  for i = 2, #self do
    result = lcm(result, self[i])
    if result == 0 then return 0 end
  end

  return result
end



--- 



--- Sorts ascending.
---
--- **Mutates the collection.**
---@return self self
function Collection:sort()
  -- First, we need to collect the values we actually want to sort.
  -- Subset assumes we're using the current coordinate space, not the proxy
  -- coordinates, so subset 1-#self gives us what we want.
  local len = #self
  local subset = self:subset(1, len)

  -- Then we sort it, and write it back to this.
  table.sort(subset._proxy)

  for i = 1, len do
    -- Let the metatable do the work here.
    -- TODO: Unmetatable-align this, benchmark difference?
    self[i] = subset[i]
  end

  return self
end



--- Sorts descending.
---
--- **Mutates the collection.**
---@return self self
function Collection:sortDesc()
  -- First, we need to collect the values we actually want to sort.
  -- Subset assumes we're using the current coordinate space, not the proxy
  -- coordinates, so subset 1-#self gives us what we want.
  local len = #self
  local subset = self:subset(1, len)

  -- Then we sort it, and write it back to this.
  table.sort(subset._proxy, function(a, b) return a > b end)

  for i = 1, len do
    -- Let the metatable do the work here.
    -- TODO: Unmetatable-align this, benchmark difference?
    self[i] = subset[i]
  end

  return self
end



--- Reverses the array.
---
--- **Mutates the collection.**
---@return self self
function Collection:reverse()
  local function swap(a, b)
    self[a], self[b] = self[b], self[a]
  end

  local len = #self

  for i = 1, len do
    swap(i, len + 1 - i)
  end

  return self
end



--- Removes duplicate values, leaving each element of the array unique.
--- This method does not preserve any ordering of the elements!
---
--- **This method wipes old data from the collection!**
---@return self self
function Collection:unique()
  local unique = {}
  local proxy = self._proxy

  for i = self.first, self.last do
    unique[proxy[i]] = true
  end

  self:wipe()
  proxy = self._proxy

  local l = 0
  for value in pairs(unique) do
    l = l + 1
    proxy[l] = value
  end
  self.first = 1
  self.last = l
  self.length = l

  return self
end



--- Keeps the elements matching the filter function provided, removing all the rest.
---
--- **This method wipes old data from the collection!**
---@param filterFunc Collection.FilterFunction
---@return self self
function Collection:filter(filterFunc)
  local matching = {}
  local l = 0
  local proxy = self._proxy

  for i = self.first, self.last do
    if filterFunc(proxy[i]) then
      l = l + 1
      matching[l] = proxy[i]
    end
  end

  self:wipe()
  self._proxy = matching

  return self
end



--- Removes elements matching the filter function provided.
---
--- **This method wipes old data from the collection!**
---@param filterFunc Collection.FilterFunction
---@return self self
function Collection:reject(filterFunc)
  return self:filter(function(...) return not filterFunc(...) end)
end



--- Returns the first element matching a filter function.
---@param filterFunc Collection.FilterFunction
---@return any? value Nil if not found.
function Collection:find(filterFunc)
  local proxy = self._proxy
  for i = self.first, self.last do
    if filterFunc(proxy[i]) then
      return proxy[i]
    end
  end
end



--- Returns the index of the first element matching a filter function.
--- Returns the first element matching a filter function.
---@param filterFunc Collection.FilterFunction
---@return integer? value Nil if not found.
function Collection:findIndex(filterFunc)
  local proxy = self._proxy
  for i = self.first, self.last do
    if filterFunc(proxy[i]) then
      return i
    end
  end
end



--- Tests if all values pass a filter function.
---@param filterFunc Collection.FilterFunction
---@return boolean
function Collection:all(filterFunc)
  local proxy = self._proxy
  for i = self.first, self.last do
    if not filterFunc(proxy[i]) then
      return false
    end
  end

  return true
end



--- Tests if any value passes the filter function.
---@param filterFunc Collection.FilterFunction
---@return boolean
function Collection:any(filterFunc)
  return self:find(filterFunc) and true or false
end



--- Tests that no value passes the filter function.
---@param filterFunc Collection.FilterFunction
---@return boolean
function Collection:none(filterFunc)
  return not self:any(filterFunc)
end



--- Creates two split partitions, A and B, where A contains all values that pass
--- the filter function, and B contains all values that do not.
---@param filterFunc Collection.FilterFunction
---@return Collection A Passing values
---@return Collection B Failing values
function Collection:partition(filterFunc)
  local pass = {}
  local pl = 0
  local fail = {}
  local fl = 0

  local proxy = self._proxy

  for i = self.first, self.last do
    if filterFunc(proxy[i]) then
      pl = pl + 1
      pass[pl] = proxy[i]
    else
      fl = fl + 1
      fail[fl] = proxy[i]
    end
  end

  return new(pass), new(fail)
end



--- Counts elements that match the filter function.
---@param filterFunc Collection.FilterFunction
---@return integer count
function Collection:countWhere(filterFunc)
  local count = 0
  local proxy = self._proxy

  for i = self.first, self.last do
    if filterFunc(proxy[i]) then
      count = count + 1
    end
  end

  return count
end



--- Sums elements that match the filter function.
---@param filterFunc Collection.FilterFunction
---@return integer count
function Collection:sumWhere(filterFunc)
  local sum = 0
  local proxy = self._proxy

  for i = self.first, self.last do
    if filterFunc(proxy[i]) then
      sum = sum + proxy[i]
    end
  end

  return sum
end



--- Multiplies elements that match the filter function.
---@param filterFunc Collection.FilterFunction
---@return integer count
function Collection:multiplyWhere(filterFunc)
  local count = 1
  local proxy = self._proxy

  for i = self.first, self.last do
    if filterFunc(proxy[i]) then
      count = count * proxy[i]
    end
  end

  return count
end



--- Rotates elements 'left' or 'right'.
--- Positive = left (first element to last), negative = right (last element to first).
---
--- **This method wipes old data from the collection!**
---@param n integer The amount to move things by.
---@return self self
function Collection:rotate(n)
  if n > 0 then
    local len = #self
    n = n % len -- Length 5, rotate 6, should result in rotation of 1.

    -- Running insertions, let the metatable handle it.
    for i = 1, n do
      len = len + 1
      self[len] = self[i]
    end
    self.first = self.first + n
  elseif n < 0 then
    local proxy = self._proxy
    n = -n % #self

    self:_shift(n)
    for i = n, 1, -1 do
      proxy[self.first - (n - i) - 1] = proxy[self.last - (n - i)]
    end
    self.first = self.first - n
    self.last = self.last - n
  else
    -- Nothing. Leaving this in for completeness
  end

  return self
end



--- Splits into groups of size n.
---@param n integer The size of each group.
---@return Collection<Collection>
function Collection:chunk(n)
  local chunks = {}
  local cn = 0

  local len = #self
  for i = 1, len + n - 1, n do
    local chunk = {}
    local _cn = 0
    for j = i, max(i + n - 1, len) do
      _cn = _cn + 1
      chunk[_cn] = self[j]
    end

    cn = cn + 1
    chunks[cn] = new(chunk)
  end

  return new(chunks)
end



--- Splits into a sliding window of size n.
---@param n integer The size of each window.
---@return Collection<Collection>
function Collection:window(n)
  local windows = {}
  local wn = 0

  local len = #self
  for i = 1, len - n + 1 do
    local window = {}
    local _wn = 0
    for j = i, i + n - 1 do
      _wn = _wn + 1
      window[_wn] = self[j]
    end

    wn = wn + 1
    windows[wn] = new(window)
  end

  return new(windows)
end



--- Flattens nested arrays
---@return Collection
function Collection:flatten()
  -- DFS
  local function dfsFlatten(t)
    local result = Collection.new()

    for i = 1, #t do
      if type(t[i]) == "table" then
        result:extend(dfsFlatten(t[i]))
      else
        result:append(t[i])
      end
    end

    return result
  end



  return dfsFlatten(self._proxy)
end



--- Zips corresponding elements of two arrays together.
---@param other Collection The other collection.
---@return Collection<Collection>
function Collection:zip(other)
  local zipped = {}

  for i = 1, max(#self, #other) do
    zipped[i] = new {self[i], other[i]}
  end

  return new(zipped)
end



--- Alternates elements from two arrays into one array. This array's first
--- element will be put first, followed by the other array's first element, and
--- so on.
---@param other Collection The other collection.
---@return Collection
function Collection:interleave(other)
  local interleaved = {}

  local l = 0
  for i = 1, max(#self, #other) do
    interleaved[l + 1] = self[i]
    interleaved[l + 2] = other[i]
    l = l + 2
  end

  return new(interleaved)
end



--- Append elements to the end of the array, but in table format already.
---@param t any[]|Collection
---@return self self
function Collection:extend(t)
  local len = #self
  local n = #t

  for i = 1, n do
    len = len + 1
    self[len] = t[i]
  end

  return self
end



--- Append elements to the end of the array.
---@param ... any The elements to append.
---@return self self
function Collection:append(...)
  return self:extend(pack(...))
end



--- Prepends elements to the beginning of the array.
---@param ... any The elements to prepend.
---@return self self
function Collection:prepend(...)
  local elements = pack(...)

  self:_shift(elements.n)
  self.first = self.first - elements.n

  for i = 1, elements.n do
    self[i] = elements[i]
  end

  return self
end



--- Swaps two elements.
---@param a integer index
---@param b integer index
---@return self self
function Collection:swap(a, b)
  self[a], self[b] = self[b], self[a]

  return self
end



return Collection