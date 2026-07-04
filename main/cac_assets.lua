local _G      = GLOBAL
local require = _G.require

Assets =
{
    Asset("IMAGE", "images/inventoryimages/cac_inventoryimages.tex"),
    Asset("ATLAS", "images/inventoryimages/cac_inventoryimages.xml"),
    Asset("ATLAS_BUILD", "images/inventoryimages/cac_inventoryimages.xml", 256),

    Asset("IMAGE", "images/customiseimages/cac_customiseimages.tex"),
    Asset("ATLAS", "images/customiseimages/cac_customiseimages.xml"),

    Asset("IMAGE", "images/ingredientimages/cac_ingredientimages.tex"),
    Asset("ATLAS", "images/ingredientimages/cac_ingredientimages.xml"),

    Asset("IMAGE", "images/minimapimages/cac_minimapimages.tex"),
    Asset("ATLAS", "images/minimapimages/cac_minimapimages.xml"),

    Asset("IMAGE", "images/recipetabimages/cac_recipetabimages.tex"),
    Asset("ATLAS", "images/recipetabimages/cac_recipetabimages.xml"),
}

-- Minimap Icons.
AddMinimapAtlas("images/minimapimages/cac_minimapimages.xml")

local CAC_ICONS =
{
    "cac_chicken",
    "cac_chicken_coop_1",
    "cac_chicken_coop_2",
    "cac_chicken_coop_3",
    "cac_chicken_egg",
    "cac_chicken_egg_cooked",
    "cac_chicken_egg_large",
    "cac_chicken_egg_large_cracked",
    "cac_chicken_egg_large2",
    "cac_chicken_egg_large3",
    "cac_chicken_egg_large4",
    "cac_chicken_egg_large5",
    "cac_chicken_egg_stack1",
    "cac_chicken_egg_stack2",
    "cac_chicken_egg_stack3",
    "cac_chickenbreakfast",
    "cac_chickenbreakfast_yotp",
    "cac_chickenburger",
    "cac_chickenburger_yotp",
    "cac_chickencoop",
    "cac_chickencroquet",
    "cac_chickencroquet_yotp",
    "cac_chickeneggsoup",
    "cac_chickeneggsoup_yotp",
    "cac_chickeneggstew",
    "cac_chickeneggstew_yotp",
    "cac_chickenmayonnaise",
    "cac_chickenmayonnaise_yotp",
    "cac_chickennuggets",
    "cac_chickennuggets_yotp",
    "cac_chickenomelette",
    "cac_chickenomelette_yotp",
    "cac_chickenrotisserie",
    "cac_chickenrotisserie_yotp",
    "cac_chickentalleggs",
    "cac_chickentalleggs_yotp",
    "cac_chickentrough",
    "cac_chickenwings",
    "cac_chickenwings_yotp",
    "dug_spotbush",
    "dug_wheatplant",
    "flour",
    "loafbread",
    "loafbread_yotp",
    "mealgrinder",
    "pepper",
    "pepper_cooked",
    "pepper_seeds",
    "spotspice",
    "spotsprig",
    "wheat",
    "wheat_cooked",
}

for k, v in pairs(CAC_ICONS) do
    RegisterInventoryItemAtlas("images/inventoryimages/cac_inventoryimages.xml", v..".tex")
end