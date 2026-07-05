local _G                = GLOBAL
local resolvefilepath   = _G.resolvefilepath
local Recipe            = _G.Recipe
local GetRecipe         = _G.GetRecipe
local GetAllRecipes     = _G.GetAllRecipes
local DeconstructRecipe = _G.DeconstructRecipe
local Ingredient        = _G.Ingredient
local TECH              = _G.TECH
local RECIPETABS        = _G.RECIPETABS
local RECIPE_GAME_TYPE  = _G.RECIPE_GAME_TYPE

local ROG               = RECIPE_GAME_TYPE.ROG
local SW                = RECIPE_GAME_TYPE.SHIPWRECKED
local HAM               = RECIPE_GAME_TYPE.PORKLAND

local ModAtlas          = "images/inventoryimages/cac_inventoryimages.xml"
local ModTabAtlas       = resolvefilepath("images/recipetabimages/cac_recipetabimages.xml")

-- Recipe Tabs for Mealing Stone.
RECIPETABS.MEALING      =
{
    str                 = "MEALING",
    sort                = 12,
    priority            = 999,
    icon                = "cac_tab_mealing.tex",
    icon_atlas          = ModTabAtlas,
    crafting_station    = true
}
	
local function AddRecipeTab(self)
    local _HandleMultiCraftingStationTabs = self.HandleMultiCraftingStationTabs
		
    function self:HandleMultiCraftingStationTabs(...)
        _HandleMultiCraftingStationTabs(self, ...)

        local recipetab = GetAllRecipes(true)["MEALING"]

        if recipetab then
            recipetab.atlas = ModTabAtlas
        end
    end
end

AddGlobalClassPostConstruct("widgets/crafttabs", "CraftTabs", AddRecipeTab)

-- I forgot how stupid the old recipes system is...
local function AddRecipe(name, ingredients, tab, tech, game_type, placer, min_spacing, nounlock, numtogive, image)
    local recipe
    
    if RECIPE_GAME_TYPE == nil then
        recipe = Recipe(name, ingredients, tab, tech, RECIPE_GAME_TYPE.COMMON, placer, nounlock, numtogive, min_spacing)
    else
        recipe = Recipe(name, ingredients, tab, tech, game_type, placer, min_spacing, nounlock, numtogive)
    end

    recipe.game_type   = game_type
    recipe.placer      = placer
    recipe.min_spacing = min_spacing
    recipe.nounlock    = nounlock
    recipe.numtogive   = numtogive
    recipe.image       = image
    recipe.atlas       = ModAtlas
    
    return recipe
end

AddRecipe("cac_chickentrough", {Ingredient("seeds", 3), Ingredient("wheat", 3, ModAtlas), Ingredient("boards", 3)},
RECIPETABS.FARM, TECH.SCIENCE_ONE, nil, "cac_chickentrough_placer", 3, false, nil, "cac_chickentrough.tex")

AddRecipe("cac_chickencoop", {Ingredient("cac_chicken", 3, ModAtlas), Ingredient("cutgrass", 6), Ingredient("boards", 4)}, 
RECIPETABS.FARM, TECH.SCIENCE_TWO, nil, "cac_chickencoop_placer", 3, false, nil, "cac_chickencoop.tex")

-- Reign of Giants.
local MEALGRINDER_ROG = AddRecipe("mealgrinder", {Ingredient("marble", 3), Ingredient("flint", 3)},
RECIPETABS.FARM, TECH.SCIENCE_TWO, ROG, "mealgrinder_placer", 2, false, nil, "mealgrinder.tex")
MEALGRINDER_ROG.sortkey = GetRecipe("meatrack").sortkey + 0.01

-- Shipwrecked.
local MEALGRINDER_SW = AddRecipe("mealgrinder", {Ingredient("limestone", 3), Ingredient("flint", 3)},
RECIPETABS.FARM, TECH.SCIENCE_TWO, SW, "mealgrinder_placer", 2, false, nil, "mealgrinder.tex")
MEALGRINDER_SW.sortkey = GetRecipe("meatrack").sortkey + 0.01

-- Hamlet.
local MEALGRINDER_HAM = AddRecipe("mealgrinder", {Ingredient("cutstone", 3), Ingredient("flint", 3)},
RECIPETABS.FARM, TECH.SCIENCE_TWO, HAM, "mealgrinder_placer", 2, false, nil, "mealgrinder.tex")
MEALGRINDER_HAM.sortkey = GetRecipe("meatrack").sortkey + 0.01

AddRecipe("flour", {Ingredient("wheat", 3, ModAtlas)},
RECIPETABS.MEALING, TECH.MEALING_ONE, nil, nil, nil, true, 2, "flour.tex")

AddRecipe("spotspice", {Ingredient("spotsprig", 3, ModAtlas)},
RECIPETABS.MEALING, TECH.MEALING_ONE, nil, nil, nil, true, 2, "spotspice.tex")

DeconstructRecipe("cac_chicken",      {})
DeconstructRecipe("cac_chicken_coop", {})