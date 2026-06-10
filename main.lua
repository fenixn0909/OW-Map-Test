display.setStatusBar(display.HiddenStatusBar)

local msPath = system.pathForFile("", system.ResourceDirectory)
package.path = package.path .. ";" .. msPath .. "/?/_mod.lua;"

local owgen = require("OGM")
owgen.startup()

-- local mfSeed = math.random( system.getTimer() )
local mfSeed = math.random()

local _world = owgen.new({
    seed = mfSeed,
    cols = 48,
    rows = 32,
    tileSize = 60,
    spots = 200,
    stages = 120,
    biome = "grass",
})

owgen.generate(_world)
owgen.init()
owgen.render(_world)

--=== Character
local character = require("character")
character.create(_world)

--=== Inventory
local inv = require("inv")
inv.startup()
inv.init()

inv.define({
	id = "mushroom",
	name = "Mushroom",
	type = "active",
	description = "Grow big!",
	on_use = function() print("used mushroom!"); return true end,
})
inv.define({
	id = "star",
	name = "Star",
	type = "active",
	description = "Invincible!",
	on_use = function() print("used star!"); return true end,
})
inv.define({
	id = "coin_magnet",
	name = "Magnet",
	type = "passive",
	events = {"coin_pickup"},
	description = "Attracts coins",
	on_trigger = function(ctx_) print("magnet pulled coin at", ctx_.x, ctx_.y) end,
})

inv.add("mushroom", 2)
inv.add("star")
inv.add("coin_magnet")

inv.show()

Runtime:addEventListener("touch", function()
	inv.toggle()
	return true
end)
