
---- Aliases between Farming Redo and X Farming.

-- Make `mod1:crop1` an alias of `mod2:crop2`.
local function alias_crop(mod1, crop1, mod2, crop2, extra_groups)
  local function full_crop(mod, crop) return string.format("%s:%s", mod, crop) end
  local function full_seed(mod, crop) return string.format("%s:seed_%s", mod, crop) end
  local function full_step(mod, crop, step) return string.format("%s:%s_%d", mod, crop, step) end
  local function get_steps(mod, crop)
    if mod == "farming" then
      return farming.registered_plants[full_crop(mod, crop)].steps
    else
      -- TODO: Update X Farming and use this simple form.
      -- return x_farming.farming_steps[full_crop(mod, crop)]

      -- In older versions of X Farming, the steps is inaccessible.
      -- We compute the steps from seed to the last step.
      local cur = full_seed(mod, crop)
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

  local full_crop1 = full_crop(mod1, crop1)
  local full_crop2 = full_crop(mod2, crop2)

  print("[asuna_alias] Aliasing crops: ", full_crop1, "->", full_crop2)

  local def1 = minetest.registered_items[full_crop1]
  local def2 = minetest.registered_items[full_crop2]

  -- Both Farming Redo and X Farming record steps somewhere, so we don't need to hardcode it.
  local steps1 = get_steps(mod1, crop1)
  local steps2 = get_steps(mod2, crop2)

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
    if j < 1 or j > steps1 then
      error(string.format("Rounding error: steps1: %d, steps2: %d, i: %d, j: %d", steps1, steps2, i, j))
    end
    step_map[i] = j
  end

  -- Transfer all the "food_*" groups so that recipies will still work.
  local groups1 = def1.groups or {}
  local groups2 = table.copy(def2.groups or {})
  for k, v in pairs(groups1) do
    if k:find("food_", 1, true) == 1 then
      groups2[k] = v
    end
  end

  -- Alias crop and seed
  minetest.register_alias_force(full_crop1, full_crop2)
  minetest.register_alias_force(full_seed(mod1, crop1), full_seed(mod2, crop2))
  for i, j in pairs(step_map) do
    minetest.register_alias_force(full_step(mod1, crop1, i), full_step(mod2, crop2, j))
  end
  minetest.override_item(full_crop2, { groups = groups2 })
end

local function farming_to_x_farming(crop)
  alias_crop("farming", crop, "x_farming", crop)
end

farming_to_x_farming("barley")
