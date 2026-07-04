local foods =
{
    cac_chickenbreakfast =
    {
        test = function(cooker, names, tags) return (tags.chickenegg and tags.chickenegg >= 1)
        and (tags.veggie and tags.veggie >= 1) and tags.spotspice and not tags.meat and not tags.dairy end,
        priority = 1,
        foodtype = "MEAT",
        perishtime = TUNING.PERISH_PRESERVED,
        health = 20,
        hunger = 37.5,
        sanity = 5,
        cooktime = 1,
        buildoverride = "cac_cook_pot_food",
        -- 1x Chicken Egg, 1x Carrot, 1x Spot Spice, 1x Twigs.
    },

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
        -- 1x Drumstick, 1x Foliage, 1x Chicken Egg, 1x Loaf of Bread.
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
        -- 1x Drumstick, 1x Flour, 1x Carrot, 1x Corn.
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
        -- 2x Chicken Egg, 1x Spot Spice, 1x Carrot.
    },

    cac_chickeneggstew =
    {
        test = function(cooker, names, tags) return (names.drumstick or names.drumstick_cooked) and tags.chickenegg
        and tags.spotspice and (names.aloe or names.aloe_cooked) end,
        priority = 35,
        foodtype = "MEAT",
        perishtime = TUNING.PERISH_MED,
        caffeinedelta = TUNING.CAFFEINE_FOOD_BONUS_SPEED,
        caffeineduration = TUNING.FOOD_SPEED_LONG,
        health = 20,
        hunger = 37.5,
        sanity = 5,
        cooktime = 1.3,
        potlevel = "low",
        buildoverride = "cac_cook_pot_food",
        -- 1x Drumstick, 1x Chicken Egg, 1x Spot Spice, 1x Aloe.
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
        -- 2x Chicken Egg, 2x Spot Spice.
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
        -- 1x Drumstick, 1x Flour, 2x Spot Spice.
    },

    cac_chickenomelette =
    {
        test = function(cooker, names, tags) return (tags.chickenegg and tags.chickenegg >= 3) end,
        priority = 0,
        foodtype = "MEAT",
        perishtime = TUNING.PERISH_MED,
        health = 3,
        hunger = 50,
        sanity = 5,
        cooktime = 0.5,
        potlevel = "high",
        buildoverride = "cac_cook_pot_food",
        -- 4x Chicken Egg.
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
            eater:AddDebuff("cac_hungerbuff", "cac_hungerbuff")
        end,
        -- 1x Chicken, 1x Spot Spice, 2x Carrot.
    },

    cac_chickentalleggs =
    {
        test = function(cooker, names, tags) return names.cac_chicken_egg_large and (tags.veggie and tags.veggie >= 1) end,
        priority = 10,
        foodtype = "MEAT",
        perishtime = TUNING.PERISH_SLOW,
        health = 60,
        hunger = 150,
        sanity = 5,
        cooktime = 2,
        potlevel = "high",
        buildoverride = "cac_cook_pot_food",
        -- 1x Chicken Egg Large, 1x Carrot, 2x Twigs.
    },

    cac_chickenwings =
    {
        test = function(cooker, names, tags) return ((names.drumstick or 0) + (names.drumstick_cooked or 0) >= 2)
        and tags.spotspice and (tags.pepper) end,
        priority = 35,
        foodtype = "MEAT",
        perishtime = TUNING.PERISH_FASTISH,
        temperature = TUNING.HOT_FOOD_BONUS_TEMP,
        temperatureduration = TUNING.FOOD_TEMP_LONG,
        health = -15,
        hunger = 37.5,
        sanity = 15,
        cooktime = 1,
        potlevel = "low",
        buildoverride = "cac_cook_pot_food",
        prefabs = { "cac_damagebuff" },
        oneatenfn = function(inst, eater)
            eater:AddDebuff("cac_damagebuff", "cac_damagebuff")
        end,
        -- 2x Drumstick, 1x Spot Spice, 1x Pepper.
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