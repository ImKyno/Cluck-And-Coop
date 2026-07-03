local _G      = GLOBAL
local require = _G.require
local cooking = require("cooking")

-- Fix for crock pots not showing foods that are merged in a single file.
-- This was fixed in DST, but it's so stupid, they check for the product instead of build, lmao.
local function CookpotsPostInit(inst)
    local function OverrideShowProduct(inst)
        local product = inst.components.stewer.product
        local recipe = cooking.recipes[inst.prefab] and cooking.recipes[inst.prefab][product]

        if recipe and recipe.buildoverride then
            inst.AnimState:OverrideSymbol("swap_cooked", recipe.buildoverride, product)
        end
    end

    if inst.components.stewer ~= nil then
        local _ondonecooking = inst.components.stewer.ondonecooking
        local _oncontinuedone = inst.components.stewer.oncontinuedone

        inst.components.stewer.ondonecooking = function(inst, ...)
            _ondonecooking(inst, ...)
            OverrideShowProduct(inst)
        end

        inst.components.stewer.oncontinuedone = function(inst, ...)
            _oncontinuedone(inst, ...)
            OverrideShowProduct(inst)
        end
    end
end

AddPrefabPostInit("cookpot",         CookpotsPostInit)
AddPrefabPostInit("portablecookpot", CookpotsPostInit)