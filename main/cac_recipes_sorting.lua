local _G           = GLOBAL
local GetRecipe    = _G.GetRecipe
local SORT_EPSILON = 0.01

local function SortAfter(recipe, target)
    if type(recipe) == "string" then
        recipe = GetRecipe(recipe)
    end

    if type(target) == "string" then
        target = GetRecipe(target)
    end

    if recipe ~= nil and target ~= nil then
        recipe.sortkey = target.sortkey + SORT_EPSILON
    end
end

local function SortBefore(recipe, target)
    if type(recipe) == "string" then
        recipe = GetRecipe(recipe)
    end

    if type(target) == "string" then
        target = GetRecipe(target)
    end

    if recipe ~= nil and target ~= nil then
        recipe.sortkey = target.sortkey - SORT_EPSILON
    end
end

SortAfter("cac_chickentrough", "fast_farmplot")
SortAfter("cac_chickencoop",   "cac_chickentrough")
SortAfter("mealgrinder",       "meatrack")