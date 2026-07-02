local _G            = GLOBAL
local require       = _G.require
local UpvalueHacker = require("tools/cac_upvaluehacker")

require("map/city_builder")

-- makecities only gets created after city_builder loads.
local _makecities       = _G.rawget(_G, "makecities")
local _placeuniquefarms = UpvalueHacker.GetUpvalue(_makecities, "placeuniquefarms")
local _placefarm        = UpvalueHacker.GetUpvalue(_placeuniquefarms, "placefarm")

local function placeuniquefarms(cities)
    _placeuniquefarms(cities)

    -- 1 Chicken farm for each city.
    _placefarm(cities[1].farmnodes, cities[1], 1, { "map/static_layouts/cac_farm_chickens" })
    _placefarm(cities[2].farmnodes, cities[2], 1, { "map/static_layouts/cac_farm_chickens" })
end

UpvalueHacker.SetUpvalue(_makecities, placeuniquefarms, "placeuniquefarms")

-- The method above is better because we can inject the setpiece directly into cities.
--[[
AddRoomPreInit("cultivated_base_2", function(room)
    room.contents = room.contents or {}
    room.contents.countstaticlayouts = room.contents.countstaticlayouts or {}

    room.contents.countstaticlayouts["CACFarmChickens"] = 1
end)
]]--