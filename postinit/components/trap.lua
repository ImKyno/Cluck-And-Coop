local _G = GLOBAL

-- Unfortunately I am rewriting this function...
-- So we can retain the chicken's name if they get trapped.
AddComponentPostInit("trap", function(self)
    function self:Harvest(doer)
        if self.issprung then
            local pos = self.inst:GetPosition()
            local timeintrap = self.inst.components.timer ~= nil
            and self.inst.components.timer:GetTimeElapsed("foodspoil") or 0

            self.inst:PushEvent("harvesttrap", { doer = doer })
                if self.onharvest ~= nil then
                    self.onharvest(self.inst)
                end

                local inventory = doer ~= nil and doer.components.inventory or nil

            if self.lootprefabs ~= nil then
                for i, v in ipairs(self.lootprefabs) do
                    local loot = _G.SpawnPrefab(v)

                    if loot ~= nil then
                        if loot.restoredatafromtrap ~= nil then
                            loot:restoredatafromtrap(self.lootdata)
                        end

                        if inventory ~= nil then
                            inventory:GiveItem(loot, nil, _G.Vector3(_G.TheSim:GetScreenPos(pos:Get())))
                        else
                            loot.Transform:SetPosition(pos:Get())
                        end

                        if loot.components.perishable ~= nil then
                            loot.components.perishable:LongUpdate(timeintrap)
                        end
                    end
                end
            end

            if self.inst:IsValid() then
                if self.inst.components.finiteuses == nil or self.inst.components.finiteuses:GetUses() > 0 then
                    self:Set()
                else
                    self:Reset()
                end
            end
        end
    end
end)