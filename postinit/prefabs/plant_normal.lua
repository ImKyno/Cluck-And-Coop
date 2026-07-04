local _G = GLOBAL

local PRODUCTS =
{
    pepper     = { build = "cac_cooking_ingredients", symbol = "pepper" },
}

local function PlantNormalPostInit(inst)
    if inst.components.crop ~= nil then
        local _OnMatured = inst.components.crop.onmatured

        if _OnMatured == nil then
            return
        end

        inst.components.crop:SetOnMatureFn(function(inst)
            if _OnMatured then
                _OnMatured(inst)
            end

            local product = inst.components.crop.product_prefab
            local data = PRODUCTS[product]

            if data == nil then
                return
            end

            if data.build and data.symbol then
                inst.AnimState:OverrideSymbol("swap_grown", data.build, data.symbol)
            end
        end)
    end
end

AddPrefabPostInit("plant_normal", PlantNormalPostInit)