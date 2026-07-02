local _G              = GLOBAL
local require         = _G.require
local GROUND          = _G.GROUND

local LAYOUT          = _G.LAYOUT
local LAYOUT_POSITION = _G.LAYOUT_POSITION
local LAYOUT_ROTATION = _G.LAYOUT_ROTATION
local PLACE_MASK      = _G.PLACE_MASK
local Layouts         = require("map/layouts").Layouts
local StaticLayout    = require("map/static_layout")

Layouts["CACFarmChickens"] = StaticLayout.Get("map/static_layouts/cac_farm_chickens",
{
    start_mask             = PLACE_MASK.IGNORE_IMPASSABLE,
    fill_mask              = PLACE_MASK.IGNORE_IMPASSABLE,
    add_topology           =
    {
        room_id            = "StaticLayou:CACFarmChickens",
        tags               = { "RoadPoison", "ChickenArea" },
    }
})

-- GROUND.FIELDS [1] | GROUND.SAVANNA [2]
Layouts["CACFarmChickens"].ground_types = { GROUND.FIELDS, GROUND.SAVANNA }