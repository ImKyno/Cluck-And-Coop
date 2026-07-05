local _G            = GLOBAL
local GetRecipe     = _G.GetRecipe
local GetAllRecipes = _G.GetAllRecipes
local SORT_EPSILON  = 0.01

local function SortAfter(recipe_name, target_name)
    local target = GetRecipe(target_name)

    if target == nil then
        return
    end

    for _, recipe in pairs(GetAllRecipes()) do
        if recipe.name == recipe_name then
            recipe.sortkey = target.sortkey + SORT_EPSILON
        end
    end
end

local function SortBefore(recipe, target)
    local target = GetRecipe(target_name)

    if target == nil then
        return
    end

    for _, recipe in pairs(GetAllRecipes()) do
        if recipe.name == recipe_name then
            recipe.sortkey = target.sortkey + SORT_EPSILON
        end
    end
end

SortAfter("cac_chickentrough", "fast_farmplot")
SortAfter("cac_chickencoop",   "cac_chickentrough")