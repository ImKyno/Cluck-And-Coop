GLOBAL.setfenv(1, GLOBAL)

function EntityScript:DebuffsEnabled()
    return self.components.debuffable == nil or self.components.debuffable:IsEnabled()
end

function EntityScript:HasDebuff(name)
    return (self.components.debuffable ~= nil and self.components.debuffable:HasDebuff(name)) or false
end

function EntityScript:GetDebuff(name)
    return (self.components.debuffable ~= nil and self.components.debuffable:GetDebuff(name)) or nil
end

function EntityScript:AddDebuff(name, prefab, data, skip_test, pre_buff_fn, buffer)
    if self.components.debuffable == nil then
        self:AddComponent("debuffable")
    end

    if skip_test or (self:DebuffsEnabled() and self.components.health ~= nil and not self.components.health:IsDead()) then
        if pre_buff_fn then
            pre_buff_fn()
        end

        self.components.debuffable:AddDebuff(name, prefab, data, buffer)
        return true
    end

    return false
end

function EntityScript:RemoveDebuff(name)
    if self.components.debuffable then
        self.components.debuffable:RemoveDebuff(name)
    end
end