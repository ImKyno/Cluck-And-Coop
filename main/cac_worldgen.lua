local _G            = GLOBAL
local require       = _G.require
local GROUND        = _G.GROUND
local UpvalueHacker = require("tools/cac_upvaluehacker")

require("map/city_builder")
modimport("main/cac_tuning.lua")

-- makecities only gets created after city_builder loads.
local _makecities       = _G.rawget(_G, "makecities")
local _placeuniquefarms = UpvalueHacker.GetUpvalue(_makecities, "placeuniquefarms")
local _placefarm        = UpvalueHacker.GetUpvalue(_placeuniquefarms, "placefarm")

local function placeuniquefarms(cities)
    _placeuniquefarms(cities)

    -- 1 Chicken farm for each city.
    _placefarm(cities[1].farmnodes, cities[1], TUNING.CAC_CHICKEN_FARM_AMOUNT, { "map/static_layouts/cac_farm_chickens" })
    _placefarm(cities[2].farmnodes, cities[2], TUNING.CAC_CHICKEN_FARM_AMOUNT, { "map/static_layouts/cac_farm_chickens" })
end

UpvalueHacker.SetUpvalue(_makecities, placeuniquefarms, "placeuniquefarms")

local RoomPrefabs =
{
    spotbush =
    {
        "BG_deeprainforest_base",
        "deeprainforest_anthill",
        "deeprainforest_ruins_exit",
        "deeprainforest_mandrakeman",
        "deeprainforest_anthill_exit",
        "deeprainforest_fireflygrove",
        "deeprainforest_flytrap_grove",
        "deeprainforest_base_nobatcave",
        "deeprainforest_ruins_entrance",
        "deeprainforest_spider_monkey_nest",
    },

    wheatplant =
    {
        "BG_plains_base",
        "plains_pogs",
        "plains_ruins",
        "plains_tallgrass",
        "plains_base_nobatcave",
    },
}

local PrefabValues =
{
    ["spotbush"]   = 0.25,
    ["wheatplant"] = 0.13,
}

for prefab, rooms in pairs(RoomPrefabs) do
    for _, roomname in ipairs(rooms) do
        AddRoomPreInit(roomname, function(room)
            room.contents = room.contents or {}
            room.contents.distributeprefabs = room.contents.distributeprefabs or {}

            local value = PrefabValues[prefab]
            room.contents.distributeprefabs[prefab] = value
        end)
    end
end