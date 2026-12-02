# FOX's Floodfill Iterator

This script allows you to floodfill any grid of data using any vector length. It functions as an iterator, like `pairs` and `ipairs`,  and uses a predicate to read from the grid and determine which cells to fill.

To download it, just open [floodfill.lua](https://github.com/FOXFigura/Floodfill/blob/main/floodfill.lua) above and find the download button on the file's toolbar! Drag and drop the script into your avatar after downloading.

# Guide

Unlike your typical library which adds functions, this one adds a function similar to `pairs` or `ipairs`.

Use of this iterator is broken down into two steps:
- [Predicate](#predicate)
- [Loop](#loop)

This guide does not go into depth on how you would write a complete and working script. You could use this code snippet as an example of how you might use this in the real world.

```lua
local floodfill = require("floodfill")

local function fill(seed_pos)
	local seed_id = world.getBlockState(seed_pos).id

	-- Grab the block at the position. Check if the block id matches the seed, and that it's within 10 blocks from the seed.
	-- A PREDICATE WITHOUT STRICT BOUNDARIES WILL CREATE AN ENDLESS LOOP
	local function predicate(pos)
		local block = world.getBlockState(pos)
		return block.id == seed_id and (pos - seed_pos):length() < 10
	end

	-- Spawns a particle at each filled block
	for pos in floodfill(seed_pos, predicate) do
		particles:newParticle("minecraft:end_rod", pos + 0.5)
	end
end

-- Create a right click keybind for floodfilling the targeted block, spawning particles at each position
keybinds:of("Trigger Floodfill in World", "key.mouse.right"):onPress(function()
	fill(player:getTargetedBlock():getPos())
end)
```

## Predicate

The predicate function is given a position as a vector of N-length. This should be used to index your grid and return `true` whenever a cell should be filled in. The predicate should also have strict boundaries to avoid endless loops, returning `false` whever appropriate.

> [!CAUTION]
> Your predicate should have strict boundaries to avoid endless loops!

In a typical floodfill of blocks, you'd see blocks with a similar ID get filled. Here's an example of that as a predicate:

```lua
local seed_pos = vec(0, 0, 0)
local seed_id = "minecraft:stone"

---@param pos Vector3
---@return boolean
local function predicate(pos)
	local block = world.getBlockState(pos)
	return block.id == seed_id and (pos - seed_pos):length() < 10
end
```

**Breakdown:**

- `block.id == seed_id` matches the block's ID at this position with the seeded ID

- `(pos - seed_pos):length() < 10` is used here as the boundary saying not to fill any blocks in a sphere past 10 blocks from the center.

## Loop

This is where you'd actually define what you want to do while filling in the grid. This is very similar to when you use `pairs` or `ipairs`. For each cell that gets successfully filled by the predicate, you are given that cell's position.

This example used for filling blocks creates a particle at each position:

```lua
local seed_pos = vec(0, 0, 0)

for pos in floodfill(seed_pos, predicate) do
	particles:newParticle("minecraft:end_rod", pos + 0.5)
end
```

Your finished code after following this guide should look a little something like this:

```lua
local floodfill = require("floodfill")

local seed_id = "minecraft:stone"
local seed_pos = vec(0, 0, 0)

local function predicate(pos)
	local block = world.getBlockState(pos)
	return block.id == seed_id and (pos - seed_pos):length() < 10
end

for pos in floodfill(seed_pos, predicate) do
	particles:newParticle("minecraft:end_rod", pos + 0.5)
end
```

## Advanced

The floodfill can be built and then stepped one cell at a time by calling its stepper function.

This is an intrinsic feature of iterators in Lua, and can be read more into here: https://www.lua.org/pil/7.1.html

```lua
local step_iterator = floodfill(seed_pos, predicate)
```

Each floodfill step function holds onto its own queue and predicate function. When it is called, the function will return the next position being filled. This can be used, for example, in a tick or render event to run the floodfill asynchrounously.

```lua
function events.tick()
	local pos = step_iterator()
	particles:newParticle("minecraft:end_rod", pos + 0.5)
end
```