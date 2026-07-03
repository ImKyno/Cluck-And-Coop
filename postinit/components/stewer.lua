local _G      = GLOBAL
local require = _G.require
local cooking = require("cooking")

-- DS doesn't have a way to give multiple foods like DST.
AddComponentPostInit("stewer", function(self)
    local _Harvest = self.Harvest

    self.Harvest = function(self, harvester, ...)
        if not self.done then
            return
        end

        local product = self.product
        local spoilage = self.product_spoilage

        local recipe = cooking.recipes[self.inst.prefab] and cooking.recipes[self.inst.prefab][product]
        local numtogive = recipe and recipe.numtogive or 1

        local result = _Harvest(self, harvester, ...)

        if result and numtogive > 1 and harvester ~= nil and harvester.components.inventory ~= nil then
            local extra = numtogive - 1
            local food = product ~= "spoiledfood" and _G.SpawnPrefab(product) or _G.SpawnPrefab("spoiled_food")

            if food then
                if food.components.stackable ~= nil then
                    food.components.stackable:SetStackSize(extra)
                end

                if food.components.perishable ~= nil then
                    food.components.perishable:SetPercent(spoilage)
                end

                local pos = _G.Vector3(_G.TheSim:GetScreenPos(self.inst.Transform:GetWorldPosition()))
                harvester.components.inventory:GiveItem(food, nil, pos)
            end
        end

        return result
    end
end)