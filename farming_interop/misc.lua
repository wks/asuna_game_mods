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

-- Make X Farming Salt an alias of Farming Redo Salt
core.register_alias_force("x_farming:salt", "farming:salt")

-- Make X Farming Sugar an alias of Farming Redo Sugar
core.register_alias_force("x_farming:sugar", "farming:sugar")

-- Bowl aliases.  We use `farming:bowl`.
do
    -- X Farming
    core.register_alias_force("x_farming:bowl", "farming:bowl")

    -- xdecor
    core.register_on_mods_loaded(function()
        if core.get_modpath("xdecor") then
            core.register_alias_force("xdecor:bowl", "farming:bowl")
        end
    end)

    -- Override the is_bowl test in X Farming.
    x_farming.asuna.is_bowl = function(item)
        return item == "farming:bowl" or
            item == "x_farming:bowl" or
            core.get_item_group(item, "xdecor_soup_bowl") == 1
    end
end

-- Conflicting recipe.  cotton * 4 only produces 1 wool, but produces 2 canvas blocks.
-- We redesign the canvas recipe to consume more cottons, but preserve the per-unit cost.
core.clear_craft({ output = "x_farming:canvas" })
core.register_craft({
    output = "x_farming:canvas 2",
    recipe = {
        { "farming:cotton", "farming:cotton", "farming:cotton" },
        { "farming:cotton", "",               "farming:cotton" },
        { "farming:cotton", "farming:cotton", "farming:cotton" },
    },
})

-- Alias the ropes.
core.register_alias_force("farming:hemp_rope", "x_farming:rope")

-- Kiwi fruit redesign
do
    -- Keep both trees, and distinguish their saplings by color.
    -- We make the Farming Redo sapling yellower.
    local sapling1_texture_new = "x_farming_kiwi_sapling.png^[hsl:-30:0:0"
    core.override_item("farming:kiwi_sapling", {
        tiles = { sapling1_texture_new },
        inventory_image = sapling1_texture_new,
        wield_image = sapling1_texture_new,
    })

    -- Transfer food groups to x_farming:kiwi_fruit (half fruit)
    -- so that it can be used as food ingredients.
    farming_interop.transfer_groups("farming:kiwi", "x_farming:kiwi_fruit")

    -- Make the whole fruits aliases.  "farming:kiwi" grows on trees.
    core.register_alias_force("farming:kiwi", "x_farming:kiwi")

    local kiwi2_def = core.registered_items["x_farming:kiwi"]
    core.override_item("x_farming:kiwi", {
        _tt_help = "Cut with Cutting Board",
        -- Let it appear in the inventory to show recipies and avoid confusion.
        groups = farming_interop.edit_groups(kiwi2_def.groups, function(groups)
            groups.not_in_creative_inventory = nil
        end),
    }, {
        -- Now x_farming:kiwi always drops itself.
        "drop",
    })

    -- Kiwi can be split using cutting board, too.
    core.register_craft({
        output = "x_farming:kiwi_fruit 2",
        type = "shapeless",
        recipe = { "x_farming:kiwi", "farming:cutting_board" },
        replacements = { { "farming:cutting_board", "farming:cutting_board" } },
    })

    -- Two half fruits (Kiwi Fruit) can be combined back to a whole fruit (Kiwi),
    -- just in case anyone wants to put a whole Kiwi fruit on the table.
    core.register_craft({
        output = "x_farming:kiwi",
        type = "shapeless",
        recipe = { "x_farming:kiwi_fruit", "x_farming:kiwi_fruit" },
    })

    -- Alias Kiwi Wood.
    core.register_alias_force("farming:kiwi_wood", "x_farming:kiwi_wood")
end

-- Melon redesign
do
    -- Remove the melon * 9 -> melon_block recipe in X Farming.
    -- By aliasing, the 1 Melon Block <==> 4 Melon Slices recipies from Farming Redo will take effect.
    core.clear_craft({
        recipe = {
            { "x_farming:melon", "x_farming:melon", "x_farming:melon" },
            { "x_farming:melon", "x_farming:melon", "x_farming:melon" },
            { "x_farming:melon", "x_farming:melon", "x_farming:melon" },
        }
    })

    -- Make both "farming:melon_8" and "x_farming:melon_fruit" the alias of "x_farming:melon_block".
    farming_interop.alias_and_transfer_groups("farming:melon_8", "x_farming:melon_block")
    core.register_alias_force("x_farming:melon_fruit", "x_farming:melon_block")

    -- Alias the melon slices.
    farming_interop.alias_and_transfer_groups("farming:melon_slice", "x_farming:melon")

    local melon_block_def = core.registered_items["x_farming:melon_block"]
    core.override_item("x_farming:melon_block", {
        _tt_help = "Cut with Cutting Board",
        groups = farming_interop.edit_groups(melon_block_def.groups, function(groups)
            groups.not_in_creative_inventory = nil
        end),
    })

    -- Reduce the Gold cost of the Golden Melon recipe.
    -- Make it consistent with Golden Carrot.
    -- Although we have the Researcher mod in Asuna, a Golden Melon is still not worth 8 gold lumps.
    core.clear_craft({ output = "x_farming:golden_melon" })
    core.register_craft({
        output = "x_farming:golden_melon",
        type = "shapeless",
        recipe = { "x_farming:melon", "default:gold_lump" },
    })
end

-- Pumpkin redesign
do
    -- Make both `farming:pumpkin_8` and `x_farming:pumpkin_fruit` aliases of `x_farming:pumpkin_block`.
    farming_interop.alias_and_transfer_groups("farming:pumpkin_8", "x_farming:pumpkin_block")
    core.register_alias_force("x_farming:pumpkin_fruit", "x_farming:pumpkin_block")

    -- `farming:pumpkin` was an alias of `farming:pumpkin_8`.
    -- It seems that transitive aliases don't work. (Observed in Luanti 5.18.1)
    -- Without this line, the "Pumpkin Block + Cutting Board -> Pumpkin Slices" recipe won't work.
    core.register_alias_force("farming:pumpkin", "x_farming:pumpkin_block")

    core.override_item("x_farming:pumpkin_block", {
        _tt_help = "Use Cutting Board to cut into pumpkin slices."
    })

    -- Remove the Jack 'O Lantern recipe from Farming Redo.
    -- We keep two Jack 'O Lanterns, but we let them convert to each other.
    core.clear_craft({ output = "farming:jackolantern" })
    core.register_craft({
        output = "farming:jackolantern",
        type = "shapeless",
        recipe = { "x_farming:pumpkin_lantern" },
    })
    core.register_craft({
        output = "x_farming:pumpkin_lantern",
        type = "shapeless",
        recipe = { "farming:jackolantern" },
    })

    local jackolantern_def = core.registered_items["farming:jackolantern"]
    core.override_item("farming:jackolantern", {
        groups = farming_interop.edit_groups(jackolantern_def.groups, function(groups)
            groups.not_in_creative_inventory = nil
        end),
    })
end

-- Rice
do
    -- Rename the seeds.
    core.override_item("farming:seed_rice", {
        description = "Upland Rice Seed",
        _tt_help = "Plant on soil.",
    })
    do
        -- Replace the first line, only.
        local old_description = core.registered_items["x_farming:seed_rice"].description
        local parts = old_description:split("\n")
        local short_desc = "Deepwater Rice Seed"
        parts[1] = short_desc
        local new_description = table.concat(parts, "\n")
        core.override_item("x_farming:seed_rice", {
            description = new_description,
            short_description = short_desc,
        })
    end

    -- Make Farming Redo's Rice an alias of X Farming's Rice Grains, and transfer food groups.
    farming_interop.alias_and_transfer_groups("farming:rice", "x_farming:rice_grains")

    -- Let Jungle Grass drop deepwater rice seeds, too.
    do
        local junglegrass_def = core.registered_items["default:junglegrass"]
        local new_drop = table.copy(junglegrass_def.drop)
        table.insert(new_drop.items, 1, { items = { "x_farming:seed_rice" }, rarity = 8 })
        core.override_item("default:junglegrass", {
            drop = new_drop,
        })
    end
end
