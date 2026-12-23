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

-- TODO: Remove one beetroot soup recipe.
-- TODO: Remove one golden carrot recipe.
-- TODO: Remove one corn to seed recipe.
-- TODO: Remove 4*cotton -> wool recipe.
