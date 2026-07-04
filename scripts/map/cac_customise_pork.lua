local map            = require("map/forest_map")
local CUSTOMISE_PORK = require("map/customise_pork")

map.TRANSLATE_TO_PREFABS["spotbushes"]  = { "spotbush" }
map.TRANSLATE_TO_PREFABS["wheatplants"] = { "wheatplant" }

-- Reorganize the sorting order, aka push them by two.
for _, item in pairs(CUSTOMISE_PORK.GROUP.resources.items) do
    if item.order >= 7 then
        item.order = item.order + 2
    end
end

CUSTOMISE_PORK.GROUP.resources.items["spotbushes"] =
{
    value   = "default",
    enable  = false,
    spinner = nil,
    atlas   = "images/customiseimages/cac_customiseimages.xml",
    image   = "customise_spotbushes.tex",
    order   = 7,
}

CUSTOMISE_PORK.GROUP.resources.items["wheatplants"] =
{
    value   = "default",
    enable  = false,
    spinner = nil,
    atlas   = "images/customiseimages/cac_customiseimages.xml",
    image   = "customise_wheatplants.tex",
    order   = 8,
}