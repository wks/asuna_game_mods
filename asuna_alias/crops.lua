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

local function full_crop(mod, crop) return string.format("%s:%s", mod, crop) end
local function full_seed(mod, crop) return string.format("%s:seed_%s", mod, crop) end
local function full_step(mod, crop, step) return string.format("%s:%s_%d", mod, crop, step) end

local function get_steps(mod, step_prefix)
    if mod == "farming" then
        return farming.registered_plants[full_crop(mod, step_prefix)].steps
    else
        -- TODO: Update X Farming and use this simple form.
        -- return x_farming.farming_steps[full_crop(mod, crop)]

        -- In older versions of X Farming, the steps is inaccessible.
        -- We compute the steps from seed to the last step.
        local cur = full_seed(mod, step_prefix)
        local steps = 0
        while true do
            local def = minetest.registered_items[cur]
            if not def.next_plant then
                break
            end

            cur = def.next_plant
            steps = steps + 1
        end

        return steps
    end
end

local function make_step_map(steps1, steps2)
    local step_map = {}
    for i = 1, steps1 do
        -- Linearly interpolate the steps.
        -- 1 -> 1; steps1 -> steps2; other steps map to the closest one, rounded down.
        local j
        if i == 1 then
            j = 1
        elseif i == steps1 then
            j = steps2
        else
            j = math.floor(1 + (i - 1) * (steps2 - 1) / (steps1 - 1))
        end
        if j < 1 or j > steps2 then
            error(string.format("Rounding error: steps1: %d, steps2: %d, i: %d, j: %d", steps1, steps2, i, j))
        end
        step_map[i] = j
    end
    return step_map
end

-- Make `mod1:crop1` an alias of `mod2:crop2`.
local function alias_crop(mod1, crop1, mod2, crop2, extra)
    extra = extra or {}

    local full_crop1 = extra.full_crop1 or full_crop(mod1, crop1)
    local full_crop2 = extra.full_crop2 or full_crop(mod2, crop2)

    print("[asuna_alias] Aliasing crops: ", full_crop1, "->", full_crop2)

    local full_seed1 = extra.full_seed1 or full_seed(mod1, crop1)
    local full_seed2 = extra.full_seed2 or full_seed(mod2, crop2)
    local step_prefix1 = extra.step_prefix1 or crop1
    local step_prefix2 = extra.step_prefix2 or crop2
    local steps1 = extra.steps1 or get_steps(mod1, step_prefix1)
    local steps2 = extra.steps2 or get_steps(mod2, step_prefix2)
    local function full_step1(i) return full_step(mod1, step_prefix1, i) end
    local function full_step2(i) return full_step(mod2, step_prefix2, i) end

    local def1 = minetest.registered_items[full_crop1]
    local def2 = minetest.registered_items[full_crop2]

    if not def1 then error(full_crop1 .. " does not exist") end
    if not def2 then error(full_crop2 .. " does not exist") end

    local step_map = make_step_map(steps1, steps2)

    -- Transfer all the "food_*" groups so that recipies will still work.
    local groups1 = def1.groups or {}
    local groups2 = table.copy(def2.groups or {})
    for k, v in pairs(groups1) do
        if k:find("food_", 1, true) == 1 then
            groups2[k] = v
        end
    end

    -- Alias crop
    minetest.register_alias_force(full_crop1, full_crop2)

    -- Alias seed if exist.  Some Farming Redo crops don't have seeds.
    if full_seed1 and full_seed2 then
        minetest.register_alias_force(full_seed1, full_seed2)
    end

    -- Alias growing steps
    for i, j in pairs(step_map) do
        minetest.register_alias_force(full_step1(i), full_step2(j))
    end
    minetest.override_item(full_crop2, { groups = groups2 })

    if extra.aliases then
        for k, v in pairs(extra.aliases) do
            minetest.register_alias_force(full_crop(mod1, k), full_crop(mod2, v))
        end
    end
end

local function farming_to_x_farming(crop, extra)
    alias_crop("farming", crop, "x_farming", crop, extra)
end

farming_to_x_farming("barley")
farming_to_x_farming("carrot", { aliases = { ["carrot_gold"] = "carrot_golden" } })
farming_to_x_farming("potato", { aliases = { ["baked_potato"] = "bakedpotato" } })
alias_crop("farming", "coffee_beans", "x_farming", "coffee", {
    step_prefix1 = "coffee",
})
farming_to_x_farming("corn")

-- Ambiguous recipe.  Cook corn and we may get farming:corn_cob or x_farming:corn_pop.
-- We let corn_pop to be cooked from seed_corn, instead.
core.clear_craft({ output = "x_farming:corn_pop" })
core.register_craft({
    type = "cooking",
    cooktime = 3,
    output = "x_farming:corn_pop",
    recipe = "x_farming:seed_corn",
})

-- For consistency, we change the Farming Redo recipe to use corn seed, too.
core.clear_craft({ output = "farming:popcorn" })
for _, entry in ipairs({ "group:food_sugar", "group:food_salt" }) do
    core.register_craft({
        output = "farming:popcorn",
        recipe = {
            { "group:food_oil", "x_farming:seed_corn",    entry },
            { "",               farming.recipe_items.pot, "" }
        },
        replacements = {
            { "group:food_pot", "farming:pot" },
            { "group:food_oil", farming.recipe_items.glass_bottle }
        }
    })
end

-- Make a corn-to-seed recipe
core.register_craft({
    output = "x_farming:seed_corn",
    recipe = {{ "x_farming:corn" }},
})

-- Make X Farming Salt an alias of Farming Redo Salt
core.register_alias_force("x_farming:salt", "farming:salt")
