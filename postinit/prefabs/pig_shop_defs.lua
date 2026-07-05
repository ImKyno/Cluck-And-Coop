local _G        = GLOBAL
local require   = _G.require
local shoptypes = require("prefabs/pig_shop_defs").SHOPTYPES

local PRICES    =
{
    TINY        = 1,
    LOW         = 3,
    MED         = 5,
    HIGH        = 10,
    HUGE        = 20,
    EGG         = TUNING.CAC_CHICKEN_EGG_LARGE_PRICE,
}

table.insert(shoptypes.pig_shop_produce, { "cac_chicken_egg_large", "oinc", PRICES.EGG  })
table.insert(shoptypes.pig_shop_produce, { "pepper",                "oinc", PRICES.LOW  })

table.insert(shoptypes.pig_shop_deli,    { "loafbread",             "oinc", PRICES.LOW  })
table.insert(shoptypes.pig_shop_deli,    { "cac_chickenbreakfast",  "oinc", PRICES.MED  })
table.insert(shoptypes.pig_shop_deli,    { "cac_chickenmayonnaise", "oinc", PRICES.MED  })
table.insert(shoptypes.pig_shop_deli,    { "cac_chickencroquet",    "oinc", PRICES.MED  })
table.insert(shoptypes.pig_shop_deli,    { "cac_chickenomelette",   "oinc", PRICES.HIGH })
table.insert(shoptypes.pig_shop_deli,    { "cac_chickenburger",     "oinc", PRICES.HIGH })
table.insert(shoptypes.pig_shop_deli,    { "cac_chickeneggsoup",    "oinc", PRICES.HIGH })
table.insert(shoptypes.pig_shop_deli,    { "cac_chickeneggstew",    "oinc", PRICES.HIGH })
table.insert(shoptypes.pig_shop_deli,    { "cac_chickennuggets",    "oinc", PRICES.HIGH })
table.insert(shoptypes.pig_shop_deli,    { "cac_chickentalleggs",   "oinc", PRICES.HUGE })
table.insert(shoptypes.pig_shop_deli,    { "cac_chickenrotisserie", "oinc", PRICES.HUGE })
table.insert(shoptypes.pig_shop_deli,    { "cac_chickenwings",      "oinc", PRICES.HUGE })

table.insert(shoptypes.pig_shop_florist, { "dug_spotbush",          "oinc", PRICES.MED  })
table.insert(shoptypes.pig_shop_florist, { "dug_wheatplant",        "oinc", PRICES.MED  })
table.insert(shoptypes.pig_shop_florist, { "pepper_seeds",          "oinc", PRICES.TINY })