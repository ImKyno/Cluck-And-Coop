local _G                = GLOBAL
local Recipe            = _G.Recipe
local DeconstructRecipe = _G.DeconstructRecipe
local Ingredient        = _G.Ingredient
local TECH              = _G.TECH
local RECIPETABS        = _G.RECIPETABS
local RECIPE_GAME_TYPE  = _G.RECIPE_GAME_TYPE
local ModAtlas          = "images/inventoryimages/cac_inventoryimages.xml"

-- I forgot how stupid the old recipes system is...
local function AddRecipe(name, ingredients, tab, tech, game_type, placer, min_spacing, image)
    local recipe
    
    if RECIPE_GAME_TYPE == nil then
        recipe = Recipe(name, ingredients, tab, tech, RECIPE_GAME_TYPE.COMMON, placer, min_spacing)
    else
        recipe = Recipe(name, ingredients, tab, tech, game_type, placer, min_spacing)
    end

    recipe.game_type   = game_type
    recipe.placer      = placer
    recipe.min_spacing = min_spacing
    recipe.image       = image
    recipe.atlas       = ModAtlas
    
    return recipe
end

AddRecipe("cac_chickentrough", {Ingredient("seeds", 3), Ingredient("wheat", 3, ModAtlas), Ingredient("boards", 3)},
RECIPETABS.FARM, TECH.SCIENCE_ONE, nil, "cac_chickentrough_placer", 3, "cac_chickentrough.tex")

AddRecipe("cac_chickencoop", {Ingredient("cac_chicken", 3, ModAtlas), Ingredient("cutgrass", 6), Ingredient("boards", 4)}, 
RECIPETABS.FARM, TECH.SCIENCE_TWO, nil, "cac_chickencoop_placer", 3, "cac_chickencoop.tex")

DeconstructRecipe("cac_chicken", {})
DeconstructRecipe("cac_chicken_coop", {})