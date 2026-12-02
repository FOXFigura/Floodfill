--[[
____  ___ __   __
| __|/ _ \\ \ / /
| _|| (_) |> w <
|_|  \___//_/ \_\
FOX's Floodfill v1.1

Github: https://github.com/FOXFigura/Floodfill
]]

---Builds and returns a table of direction vectors at each axis
---@generic v: Vector
---@param vec v
---@return v[] dirs
---@return integer size
---@nodiscard
local function build_dirs(vec)
	local zero = vec:copy():reset()

	local dirs = {}
	for i = #vec, 1, -1 do
		for v = -1, 1, 2 do
			local dir = zero:copy()
			dir[i] = v
			dirs[#dirs + 1] = dir
		end
	end

	return dirs, #dirs
end

---Builds an iterator where the construction
---
---```lua
---for pos in floodfill(start_pos, predicate) do
---```
---
---traverses an N-dimensional grid of cells, returning neighboring cells following the predicate.
---@generic v: Vector
---@param start_pos v
---@param predicate fun(pos: v, dist: integer): boolean?
---@return fun(): (pos: v, dist: integer)
local function floodfill(start_pos, predicate)
	-- Validate seed against predicate
	if not predicate(start_pos, 0) then
		return function() end
	end

	---@type table<string, true>, [Vector, integer][]
	local done, next = { [tostring(start_pos)] = true }, { { start_pos, 0 } }
	local next_read, next_write = 1, 2
	local dirs, size = build_dirs(start_pos)

	return function()
		if not next[next_read] then return end

		-- Grab next cell
		local pos, dist = next[next_read][1], next[next_read][2]
		next_read = next_read + 1

		-- Queue neighbors
		for i = 1, size do
			local _pos = pos + dirs[i]
			local key = tostring(_pos)

			if not done[key] and predicate(_pos, dist) == true then
				next[next_write] = { _pos, dist + 1 }
				next_write = next_write + 1

				done[key] = true
			end
		end

		return pos, dist
	end
end

return floodfill
