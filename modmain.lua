local _G      = GLOBAL
local require = _G.require

require("strings/cac_strings")

local INIT_STRINGS_CHARACTERS =
{
    "wilson",
    "willow",
    "wolfgang",
    "wendy",
    "wx78",
    "wickerbottom",
    "woodie",
    "waxwell",
    "wagstaff",
    "wathgrithr",
    "webber",
    "walani",
    "warly",
    "woodlegs",
    "wilba",
    "wormwood",
    "wheeler",
}

for _, v in pairs(INIT_STRINGS_CHARACTERS) do
    require("strings/characters/cac_speech_"..v)
end

modimport("main/init_main.lua")

-- Not to be confused with the above, this is game env instead of mod env.
-- NEEDS TO BE LOADED AFTER STRINGS AND MAIN IMPORTS.
require("cac_main")

modimport("postinit/init_postinit.lua")