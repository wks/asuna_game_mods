farming_interop = {}

local modname = minetest.get_current_modname()
local modpath = minetest.get_modpath(modname)

dofile(modpath .. "/crop_helpers.lua")
dofile(modpath .. "/remove_recipies.lua")
dofile(modpath .. "/farming_redo_crops.lua")
dofile(modpath .. "/misc.lua")
