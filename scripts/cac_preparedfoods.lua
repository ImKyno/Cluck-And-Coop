local foods =
{
    cac_chickenburger =
    {
        test = function(cooker, names, tags) return (names.drumstick or names.drumstick_cooked) and tags.foliage
        and tags.chickenegg and (tags.bread or names.ge_bread) end,
        priority = 35,
        foodtype = "MEAT",
        perishtime = TUNING.PERISH_MED,
        health = 10,
        hunger = 75,
        sanity = 5,
        cooktime = 1,
        buildoverride = "cac_cook_pot_food",
        -- 1x Drumstick, 1x Foliage, 1x Chicken Egg, 1x Loaf of Bread. Hunger Dish.
    },

    cac_chickencroquet =
    {
        test = function(cooker, names, tags) return (names.drumstick or names.drumstick_cooked)
        and (tags.flour or names.ingr_flour) and tags.veggie and not tags.spotspice end,
        priority = 30,
        foodtype = "MEAT",
        perishtime = TUNING.PERISH_MED,
        health = 5,
        hunger = 32.5,
        sanity = 33,
        cooktime = 1.5,
        buildoverride = "cac_cook_pot_food",
        -- 1x Drumstick, 1x Flour, 1x Carrot, 1x Corn. Sanity Dish.
    },

    cac_chickeneggsoup =
    {
        test = function(cooker, names, tags) return (tags.chickenegg and tags.chickenegg >= 2) and tags.spotspice
        and tags.veggie end,
        priority = 35,
        foodtype = "MEAT",
        perishtime = TUNING.PERISH_SLOW,
        temperature = TUNING.HOT_FOOD_BONUS_TEMP,
        temperatureduration = TUNING.FOOD_TEMP_LONG,
        health = 20,
        hunger = 37.5,
        sanity = 15,
        cooktime = 1.2,
        potlevel = "low",
        buildoverride = "cac_cook_pot_food",
        -- 2x Chicken Egg, 1x Spot Spice, 1x Carrot. Balanced Dish + Side Effect.
    },

    cac_chickeneggstew =
    {
        test = function(cooker, names, tags) return (names.drumstick or names.drumstick_cooked) and tags.chickenegg
        and tags.spotspice and (names.aloe or names.aloe_cooked) end,
        priority = 35,
        foodtype = "MEAT",
        perishtime = TUNING.PERISH_MED,
        health = 20,
        hunger = 37.5,
        sanity = 5,
        cooktime = 1.3,
        potlevel = "low",
        buildoverride = "cac_cook_pot_food",
        prefabs = { "cac_speedbuff" },
        oneatenfn = function(inst, eater)
            -- eater:AddFoodDebuff("cac_speedbuff", "cac_speedbuff")
        end,
        -- 1x Drumstick, 1x Chicken Egg, 1x Spot Spice, 1x Aloe. Side Effect Dish.
    },

    cac_chickenmayonnaise =
    {
        test = function(cooker, names, tags) return (tags.chickenegg and tags.chickenegg >= 2)
        and (tags.spotspice and tags.spotspice >= 2) and not tags.chicken end,
        priority = 30,
        foodtype = "MEAT",
        perishtime = TUNING.PERISH_SUPERSLOW,
        health = 30,
        hunger = 25,
        sanity = 0,
        cooktime = 2,
        buildoverride = "cac_cook_pot_food",
        -- 2x Chicken Egg, 2x Spot Spice. -- Health Dish.
    },

    cac_chickennuggets =
    {
        test = function(cooker, names, tags) return (names.drumstick or names.drumstick_cooked)
        and (tags.flour or names.ingr_flour) and tags.spotspice and not tags.veggie end,
        priority = 35,
        foodtype = "MEAT",
        perishtime = TUNING.PERISH_FASTISH,
        health = 40,
        hunger = 37.5,
        sanity = 5,
        cooktime = .5,
        potlevel = "low",
        buildoverride = "cac_cook_pot_food",
        -- 1x Drumstick, 1x Flour, 2x Spot Spice. -- Health Dish.
    },

    cac_chickenrotisserie =
    {
        test = function(cooker, names, tags) return tags.chicken and tags.spotspice
        and (tags.veggie or tags.foliage) and not tags.inedible end,
        priority = 35,
        foodtype = "MEAT",
        perishtime = TUNING.PERISH_PRESERVED,
        health = 30,
        hunger = 150,
        sanity = 10,
        cooktime = 2.5,
        potlevel = "low",
        buildoverride = "cac_cook_pot_food",
        prefabs = { "cac_hungerbuff" },
        oneatenfn = function(inst, eater)
            -- eater:AddFoodDebuff("cac_hungerbuff", "cac_hungerbuff")
        end,
        -- 1x Chicken, 1x Spot Spice, 2x Carrot. Hunger + Side Effect Dish.
    },

    cac_chickenwings =
    {
        test = function(cooker, names, tags) return ((names.drumstick or 0) + (names.drumstick_cooked or 0) >= 2)
        and tags.spotspice and (tags.pepper) end,
        priority = 35,
        foodtype = "MEAT",
        perishtime = TUNING.PERISH_FASTISH,
        temperature = TUNING.HOT_FOOD_BONUS_TEMP,
        temperatureduration = TUNING.BUFF_FOOD_TEMP_DURATION,
        health = -15,
        hunger = 37.5,
        sanity = 15,
        cooktime = 1,
        potlevel = "low",
        buildoverride = "cac_cook_pot_food",
        prefabs = { "cac_damagebuff" },
        oneatenfn = function(inst, eater)
            -- eater:AddFoodDebuff("cac_damagebuff", "cac_damagebuff")
        end,
        -- 2x Drumstick, 1x Spot Spice, 1x Pepper. Side Effect Dish.
    },

    loafbread =
    {
        test = function(cooker, names, tags) return (tags.flour and tags.flour >= 3) and not names.twigs end,
        priority = 30,
        foodtype = "VEGGIE",
        perishtime = TUNING.PERISH_SUPERSLOW,
        health = 1,
        hunger = 4.6875,
        sanity = 0,
        numtogive = 3,
        cooktime = 1,
        potlevel = "low",
        buildoverride = "cac_cook_pot_food",
        -- 4x Flour. Ingredient Dish.
    },
}

for k, v in pairs(foods) do
    v.name     = k
    v.weight   = v.weight or 1
    v.priority = v.priority or 0
end

return foods