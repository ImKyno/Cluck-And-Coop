local _G = GLOBAL

local INIT_MAIN_MISC =
{
    "tuning",
    "assets",
    "floatable", -- From [API] Floatable Items.
    "prefabs",
    "recipes",
    -- "recipes_sorting",
    "actions",
    -- "cooking",
}

for _, v in pairs(INIT_MAIN_MISC) do
    modimport("main/cac_"..v..".lua")
end