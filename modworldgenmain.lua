local _G      = GLOBAL
local require = _G.require

local INIT_WORLDGEN =
{
    "static_layouts",
    "worldgen",
}

for _, v in pairs(INIT_WORLDGEN) do
    modimport("main/cac_"..v..".lua")
end