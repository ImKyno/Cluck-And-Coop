local _G = GLOBAL

-- Make all seeds a valid fuel for Animal Trough.
local function SeedsPostInit(inst)
    if inst.components.edible ~= nil then
        if inst.components.edible.foodtype == "SEEDS" then
            if not inst.components.fuel then
                inst:AddComponent("fuel")
            end

            if inst.components.fuel ~= nil then
                inst.components.fuel.fueltype = "CHICKENFOOD"
                inst.components.fuel.fuelvalue = TUNING.MED_FUEL
            end
        end
    end
end

AddPrefabPostInitAny(SeedsPostInit)