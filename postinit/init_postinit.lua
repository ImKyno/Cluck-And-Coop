local _G = GLOBAL

local INIT_POSTINIT_MISC =
{
    "entityscript",
}

local INIT_POSTINIT_BRAINS =
{
    "piko",
}

local INIT_POSTINIT_COMPONENTS =
{
    "stewer",
    "trap",
}

local INIT_POSTINIT_PREFABS =
{
    "any",
    "cookpots",
    "pig_shop_defs",
    "plant_normal",
}

local INIT_POSTINIT_SCREENS =
{
    "consolescreen",
}

local INIT_POSTINIT_WIDGETS =
{
    "recipepopup",
}

for _, v in pairs(INIT_POSTINIT_MISC) do
    modimport("postinit/cac_"..v..".lua")
end

for _, v in pairs(INIT_POSTINIT_BRAINS) do
    modimport("postinit/brains/"..v.."brain.lua")
end

for _, v in pairs(INIT_POSTINIT_COMPONENTS) do
    modimport("postinit/components/"..v..".lua")
end

for _, v in pairs(INIT_POSTINIT_PREFABS) do
    modimport("postinit/prefabs/"..v..".lua")
end

for _, v in pairs(INIT_POSTINIT_SCREENS) do
    modimport("postinit/screens/"..v..".lua")
end

for _, v in pairs(INIT_POSTINIT_WIDGETS) do
    modimport("postinit/widgets/"..v..".lua")
end