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

    -- Transfer food groups to x_farming:kiwi_fruit
    farming_interop.transfer_groups("farming:kiwi", "x_farming:kiwi_fruit")

    -- Make the fruit aliases.  "farming:kiwi" grows on trees.
    core.register_alias_force("farming:kiwi", "x_farming:kiwi")

    local kiwi2_def = core.registered_items["x_farming:kiwi"]
    local kiwi2_groups_new = table.copy(kiwi2_def.groups)
    -- Show it in recipies.
    kiwi2_groups_new.not_in_creative_inventory = nil

    core.override_item("x_farming:kiwi", {
        groups = kiwi2_groups_new,
        -- One (whole) Kiwi always drops two (half) Kiwi Fruits.
        drop = {
            max_items = 1,
            items = {
                {
                    items = { "x_farming:kiwi_fruit 2" },
                    rarity = 1,
                }
            },
        },
    })

    -- Kiwi can be split using cutting board, too.
    core.register_craft({
        output = "x_farming:kiwi_fruit 2",
        type = "shapeless",
        recipe = { "x_farming:kiwi", "farming:cutting_board" },
        replacements = { { "farming:cutting_board", "farming:cutting_board" } },
    })

    -- Two Kiwi Fruits can be combined back to one,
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
