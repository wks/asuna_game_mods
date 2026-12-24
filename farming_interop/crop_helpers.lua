---- Aliases between Farming Redo and X Farming.

--- Utility functions

local function add_groups(name, groups)
    local def = core.registered_items[name]
    local new_groups = table.copy(def.groups or {})
    for k, v in pairs(groups) do
        new_groups[k] = v
    end
    core.override_item(name, { groups = new_groups })
end

farming_interop.add_groups = add_groups

local function transfer_groups(item1, item2)
    local def1 = core.registered_items[item1]
    local def2 = core.registered_items[item2]

    if not def1 then error(item1 .. " does not exist") end
    if not def2 then error(item2 .. " does not exist") end

    -- Transfer all the "food_*" groups so that recipies will still work.
    local groups1 = def1.groups or {}
    local groups2 = table.copy(def2.groups or {})
    for k, v in pairs(groups1) do
        if k:find("food_", 1, true) == 1 then
            groups2[k] = v
        end
    end
    core.override_item(item2, { groups = groups2 })
end

farming_interop.transfer_groups = transfer_groups

local function edit_groups(groups, callback)
    callback(groups)
    return groups
end

farming_interop.edit_groups = edit_groups

local function alias_and_transfer_groups(item1, item2)
    transfer_groups(item1, item2)
    core.register_alias_force(item1, item2)
end

farming_interop.alias_and_transfer_groups = alias_and_transfer_groups

local function full_crop(mod, crop) return string.format("%s:%s", mod, crop) end
local function full_seed(mod, crop) return string.format("%s:seed_%s", mod, crop) end

-- Make `mod1:crop1` an alias of `mod2:crop2`.
local function alias_crop(mod1, crop1, mod2, crop2, extra)
    extra = extra or {}

    local full_crop1 = extra.full_crop1 or full_crop(mod1, crop1)
    local full_crop2 = extra.full_crop2 or full_crop(mod2, crop2)

    print("[asuna_alias] Aliasing crops: ", full_crop1, "->", full_crop2)

    local full_seed1 = extra.full_seed1 or full_seed(mod1, crop1)
    local full_seed2 = extra.full_seed2 or full_seed(mod2, crop2)

    -- Alias crop
    alias_and_transfer_groups(full_crop1, full_crop2)

    -- Alias seed if exist.  Some Farming Redo crops don't have seeds.
    if core.registered_items[full_seed1] and core.registered_items[full_seed2] then
        alias_and_transfer_groups(full_seed1, full_seed2)
    end

    if extra.aliases then
        for k, v in pairs(extra.aliases) do
            alias_and_transfer_groups(full_crop(mod1, k), full_crop(mod2, v))
        end
    end
end

-- Use a crop from Farming Redo.
function farming_interop.farming_use(crop)
    farming.asuna.register_decoration(crop)
end

-- Aliases a crop from Farming Redo to the X Farming counterpart.
function farming_interop.farming_to(crop, mod2, crop2, extra)
    alias_crop("farming", crop, mod2, crop2, extra)
end

-- Aliases a crop from Farming Redo to the X Farming counterpart.
function farming_interop.farming_to_x_farming(crop, extra)
    alias_crop("farming", crop, "x_farming", crop, extra)
end

-- Skip a crop from Farming Redo and don't use it for decoration.
function farming_interop.farming_skip(crop)
    -- Do nothing
end
