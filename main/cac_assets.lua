local _G      = GLOBAL
local require = _G.require

Assets =
{
    Asset("IMAGE", "images/inventoryimages/cac_inventoryimages.tex"),
    Asset("ATLAS", "images/inventoryimages/cac_inventoryimages.xml"),
    Asset("ATLAS_BUILD", "images/inventoryimages/cac_inventoryimages.xml", 256),

    Asset("IMAGE", "images/minimapimages/cac_minimapimages.tex"),
    Asset("ATLAS", "images/minimapimages/cac_minimapimages.xml"),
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
    "cac_chickenburger",
    "cac_chickencoop",
    "cac_chickencroquet",
    "cac_chickeneggstew",
    "cac_chickenmayonnaise",
    "cac_chickennuggets",
    "cac_chickenrotisserie",
    "cac_chickentrough",
    "cac_chickenwings",
}

for k, v in pairs(CAC_ICONS) do
    RegisterInventoryItemAtlas("images/inventoryimages/cac_inventoryimages.xml", v..".tex")
end