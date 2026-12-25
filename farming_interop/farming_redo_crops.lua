farming_interop.farming_use("artichoke")
farming_interop.farming_use("asparagus")
farming_interop.farming_to_x_farming("barley")
farming_interop.farming_use("beans")
farming_interop.farming_to_x_farming("beetroot", { aliases = { beetroot_soup = "beetroot_soup" }})
farming_interop.farming_to("blackberry", "naturalbiomes", "blackberry")
farming_interop.farming_use("blueberry") -- We let it co-exist with default:blueberries
farming_interop.farming_use("cabbage")
farming_interop.farming_to_x_farming("carrot", { aliases = { carrot_gold = "carrot_golden" }})
farming_interop.farming_use("chili")
farming_interop.farming_to_x_farming("cocoa", { full_crop1 = "farming:cocoa_beans", full_crop2 = "x_farming:cocoa_bean" })
farming_interop.farming_to_x_farming("coffee", { full_crop1 = "farming:coffee_beans" })
farming_interop.farming_to_x_farming("corn", { aliases = { corn_cob = "roasted_corn" }})
farming_interop.farming_use("cotton")
farming_interop.farming_use("cucumber")
farming_interop.farming_use("eggplant")
farming_interop.farming_use("garlic")
farming_interop.farming_use("ginger")
farming_interop.farming_use("grapes")
farming_interop.farming_use("hemp")
farming_interop.farming_skip("kiwi") -- See below, and misc.lua
farming_interop.farming_use("lettuce")
farming_interop.farming_skip("melon") -- See misc.lua
farming_interop.farming_use("mint")
farming_interop.farming_skip("oat") -- We use farming:oat, but no wild oat on any biome.
farming_interop.farming_use("onion")
farming_interop.farming_use("parsley")
farming_interop.farming_use("pea")
farming_interop.farming_use("pepper")
farming_interop.farming_use("pineapple")
farming_interop.farming_to_x_farming("potato", { aliases = { baked_potato = "bakedpotato" }})
farming_interop.farming_skip("pumpkin") -- See misc.lua
farming_interop.farming_use("raspberry")
farming_interop.farming_use("rhubarb")
farming_interop.farming_use("rice") --  See misc.lua
farming_interop.farming_skip("rye") -- We use farming:rye, but no wild oat on any biome.
farming_interop.farming_to_x_farming("soy", { full_crop1 = "farming:soy_pod", full_crop2 = "x_farming:soybean", aliases = { soy_milk = "bottle_soymilk" } })
farming_interop.farming_use("spinach")
farming_interop.farming_to_x_farming("strawberry", { full_crop1 = "ethereal:strawberry" })
farming_interop.farming_use("sunflower")
farming_interop.farming_use("tomato")
farming_interop.farming_use("vanilla")
farming_interop.farming_use("wheat")

-- Enable Kiwi tree decoration from Farming Redo.
farming.asuna.register_kiwi_trees_decoration()
