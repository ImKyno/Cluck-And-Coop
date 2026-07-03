local _G          = GLOBAL
local require     = _G.require
local cooking     = require("cooking")
local ingredients = cooking.ingredients

require("craftpot/ingredienttags")

-- Function to insert new values for ingredients while keeping old values.
-- Not to self: I really hate the cooking system for ingredients.
-- Source: https://forums.kleientertainment.com/forums/topic/69732-dont-use-addingredientvalues-in-mods/
local function InsertIngredientValues(names, tags, cancook, candry, keepoldvalues)
    for _, name in pairs(names) do
        if ingredients[name] == nil then
            ingredients[name] = {tags = {}}

            if cancook then
                ingredients[name .. "_cooked"] = {tags = {}}
            end

            if candry then
                ingredients[name .. "_dried"] = {tags = {}}
            end

            for tagname, tagval in pairs(tags) do
                ingredients[name].tags[tagname] = tagval

                if cancook then
                    ingredients[name .. "_cooked"].tags.precook = 1
                    ingredients[name .. "_cooked"].tags[tagname] = tagval
                end

                if candry then
                    ingredients[name .. "_dried"].tags.dried = 1
                    ingredients[name .. "_dried"].tags[tagname] = tagval
                end
            end
        else
            for tagname, tagval in pairs(tags) do
                if ingredients[name].tags[tagname] == nil or not keepoldvalues then
                    ingredients[name].tags[tagname] = tagval
                end

                if cancook then
                    if ingredients[name .. "_cooked"] == nil then
                        ingredients[name .. "_cooked"] = {tags = {}}
                    end

                    if ingredients[name .. "_cooked"].tags.precook == nil or not keepoldvalues then
                        ingredients[name .. "_cooked"].tags.precook = 1
                    end

                    if ingredients[name .. "_cooked"].tags[tagname] == nil or not keepoldvalues then
                        ingredients[name .. "_cooked"].tags[tagname] = tagval
                    end
                end

                if candry then
                    if ingredients[name .. "_dried"] == nil then
                        ingredients[name .. "_dried"] = { tags = {} }
                    end

                    if ingredients[name .. "_dried"].tags.dried == nil or not keepoldvalues then
                        ingredients[name .. "_dried"].tags.dried = 1
                    end

                    if ingredients[name .. "_dried"].tags[tagname] == nil or not keepoldvalues then
                        ingredients[name .. "_dried"].tags[tagname] = tagval
                    end
                end
            end
        end
    end
end

-- InsertIngredientValues(names, tags, cancook, candry, keepoldvalues)
InsertIngredientValues({"cac_chicken"},           { chicken    = 1 })
InsertIngredientValues({"cac_chicken_coop"},      { chicken    = 1 })
InsertIngredientValues({"cac_chicken_egg"},       { chickenegg = 1, egg      = 1 }, true)
InsertIngredientValues({"cac_chicken_egg_large"}, { chickenegg = 2, egg      = 2 })
InsertIngredientValues({"flour"},                 { flour      = 1, inedible = 1 })
InsertIngredientValues({"foliage"},               { foliage    = 1 },               false, false, false)
InsertIngredientValues({"loafbread"},             { bread      = 1 })
InsertIngredientValues({"spotspice"},             { spotspice  = 1 })
InsertIngredientValues({"pepper"},                { pepper     = 1, veggie   = 1 }, true,  false, false)

local CAC_PREPAREDFOODS = require("cac_preparedfoods")

for _, cooker in pairs(TUNING.CAC_COOKPOTS) do
    for name, recipe in pairs(CAC_PREPAREDFOODS) do
        AddCookerRecipe(cooker, recipe)
    end
end