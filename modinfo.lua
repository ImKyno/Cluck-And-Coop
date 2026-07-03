name                          = "Cluck And Coop"
version                       = "1.0-A"

description                   =
[[
A standalone port of the Chickens and Chicken Coop from the Heap of Foods Mod for Don't Starve Together.
Raise chickens, collect eggs, and build your own coop!
]]

forumthread                   = "" -- Why is this a required thing to even start the mod ???

author                        = "Kyno and glooms"
api_version                   = 6
priority                      = -15


dont_starve_compatible        = true
reign_of_giants_compatible    = true
shipwrecked_compatible        = true
hamlet_compatible             = true

icon_atlas                    = "ModiconCAC.xml"
icon                          = "ModiconCAC.tex"

local FARM_AMOUNT_LABEL       = "Chicken Farm Setpiece Amount"
local FARM_AMOUNT_OPTIONS     =
{
    {
        description           = "1 (Default)",
        hover                 = "Spawns 1 Chicken Farm per city.",
        data                  = 1
    },
    {
        description           = "2",
        hover                 = "Spawns 2 Chicken Farms per city.",
        data                  = 2
    },
    {
        description           = "3",
        hover                 = "Spawns 3 Chicken Farms per city.",
        data                  = 3
    }
}

local EGG_LARGE_PRICE_LABEL   = "Large Chicken Egg Price"
local EGG_LARGE_PRICE_OPTIONS =
{
    {
        description           = "5 Oincs",
        data                  = 5
    },
    {
        description           = "10 Oincs",
        data                  = 10
    },
    {
        description           = "15 Oincs",
        data                  = 15
    },
    {
        description           = "20 Oincs (Default)",
        data                  = 20
    },
    {
        description           = "25 Oincs",
        data                  = 25
    },
    {
        description           = "30 Oincs",
        data                  = 30
    }
}

configuration_options         =
{
    {
        name                  = "FARM_AMOUNT",
        label                 = FARM_AMOUNT_LABEL,
        options               = FARM_AMOUNT_OPTIONS,
        default               = 1
    },
    {
        name                  = "EGG_LARGE_PRICE",
        label                 = EGG_LARGE_PRICE_LABEL,
        options               = EGG_LARGE_PRICE_OPTIONS,
        default               = 20
    },
}