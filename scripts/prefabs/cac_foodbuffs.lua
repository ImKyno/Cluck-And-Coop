----------------------------------------------------------------------
-- Damage Debuff.
----------------------------------------------------------------------
local function AddDamageAbsorb(inst, target)
    if target.components.health == nil then
        return
    end

    if inst._original_absorb == nil then
        inst._original_absorb = target.components.health.absorb
    end

    target.components.health:SetAbsorptionAmount(inst._original_absorb - TUNING.CAC_DAMAGEBUFF_MODIFIER)
end

local function RemoveDamageAbsorb(inst, target)
    if target.components.health == nil then
        return
    end

    target.components.health:SetAbsorptionAmount(inst._original_absorb or 0)
end

local function OnAttachedDamage(inst, target)
    inst.entity:SetParent(target.entity)
    inst.Transform:SetPosition(0, 0, 0)

    if target.components.talker and target:HasTag("player") then
        target.components.talker:Say(GetString(target.prefab, "ANNOUNCE_CAC_DAMAGEBUFF_START"))
    end

    if target.components.combat ~= nil then
        target.components.combat:AddDamageModifier("cac_damagebuff", TUNING.CAC_DAMAGEBUFF_MODIFIER)
    end

    -- DS has no absorb modifiers, so we gotta work with what we have.
    -- First, save the absorb if they had any. Then, if they had an absorb, add us along.
    if target.components.health ~= nil then
        AddDamageAbsorb(inst, target)
    end

    inst:ListenForEvent("death", function()
        inst.components.debuff:Stop()
    end, target)
end

local function OnTimerDoneDamage(inst, data)
    if data.name == "cac_damagebuff" then
        inst.components.debuff:Stop()
    end
end

local function OnDetachedDamage(inst, target)
    if target.components.talker and target:HasTag("player") then
        target.components.talker:Say(GetString(target.prefab, "ANNOUNCE_CAC_DAMAGEBUFF_END"))
    end

    if target.components.combat ~= nil then
        target.components.combat:RemoveDamageModifier("cac_damagebuff")
    end

    if target.components.health ~= nil then
        RemoveDamageAbsorb(inst, target)
    end

    inst:Remove()
end

local function OnExtendedDamage(inst, target)
    inst.components.timer:StopTimer("cac_damagebuff")
    inst.components.timer:StartTimer("cac_damagebuff", TUNING.CAC_DAMAGEBUFF_DURATION)

    if target.components.talker and target:HasTag("player") then
        target.components.talker:Say(GetString(target.prefab, "ANNOUNCE_CAC_DAMAGEBUFF_START"))
    end

    if target.components.combat ~= nil then
        target.components.combat:AddDamageModifier("cac_damagebuff", TUNING.CAC_DAMAGEBUFF_MODIFIER)
    end

    if target.components.health ~= nil then
        AddDamageAbsorb(inst, target)
    end
end

local function damagefn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:Hide()

    inst.persists = false

    inst:AddTag("NOCLICK")
    inst:AddTag("NOBLOCK")
    inst:AddTag("CLASSIFIED")

    inst:AddComponent("debuff")
    inst.components.debuff:SetAttachedFn(OnAttachedDamage)
    inst.components.debuff:SetDetachedFn(OnDetachedDamage)
    inst.components.debuff:SetExtendedFn(OnExtendedDamage)
    inst.components.debuff.keepondespawn = true

    inst:AddComponent("timer")
    inst.components.timer:StartTimer("cac_damagebuff", TUNING.CAC_DAMAGEBUFF_DURATION)

    inst:ListenForEvent("timerdone", OnTimerDoneDamage)

    return inst
end
----------------------------------------------------------------------
-- Hunger Rate Debuff.
----------------------------------------------------------------------
local function OnAttachedHunger(inst, target)
    inst.entity:SetParent(target.entity)
    inst.Transform:SetPosition(0, 0, 0)

    if target.components.talker and target:HasTag("player") then
        target.components.talker:Say(GetString(target.prefab, "ANNOUNCE_CAC_HUNGERBUFF_START"))
    end

    if target.components.hunger ~= nil then
        target.components.hunger:AddBurnRateModifier("cac_hungerbuff", TUNING.CAC_HUNGERBUFF_MODIFIER)
    end

    inst:ListenForEvent("death", function()
        inst.components.debuff:Stop()
    end, target)
end

local function OnTimerDoneHunger(inst, data)
    if data.name == "cac_hungerbuff" then
        inst.components.debuff:Stop()
    end
end

local function OnDetachedHunger(inst, target)
    if target.components.talker and target:HasTag("player") then
        target.components.talker:Say(GetString(target.prefab, "ANNOUNCE_CAC_HUNGERBUFF_END"))
    end

    if target.components.hunger ~= nil then
        target.components.hunger:RemoveBurnRateModifier("cac_hungerbuff")
    end

    inst:Remove()
end

local function OnExtendedHunger(inst, target)
    inst.components.timer:StopTimer("cac_hungerbuff")
    inst.components.timer:StartTimer("cac_hungerbuff", TUNING.CAC_HUNGERBUFF_DURATION)

    if target.components.talker and target:HasTag("player") then
        target.components.talker:Say(GetString(target.prefab, "ANNOUNCE_CAC_HUNGERBUFF_START"))
    end

    if target.components.hunger ~= nil then
        target.components.hunger:AddBurnRateModifier("cac_hungerbuff", TUNING.CAC_HUNGERBUFF_MODIFIER)
    end
end

local function hungerfn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:Hide()

    inst.persists = false

    inst:AddTag("NOCLICK")
    inst:AddTag("NOBLOCK")
    inst:AddTag("CLASSIFIED")

    inst:AddComponent("debuff")
    inst.components.debuff:SetAttachedFn(OnAttachedHunger)
    inst.components.debuff:SetDetachedFn(OnDetachedHunger)
    inst.components.debuff:SetExtendedFn(OnExtendedHunger)
    inst.components.debuff.keepondespawn = true

    inst:AddComponent("timer")
    inst.components.timer:StartTimer("cac_hungerbuff", TUNING.CAC_HUNGERBUFF_DURATION)

    inst:ListenForEvent("timerdone", OnTimerDoneHunger)

    return inst
end

return Prefab("cac_damagebuff", damagefn),
Prefab("cac_hungerbuff", hungerfn)