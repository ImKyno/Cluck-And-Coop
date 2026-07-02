local assets =
{
    Asset("ANIM", "anim/cac_chicken_eggs_large.zip"),
    Asset("ANIM", "anim/cac_chicken_eggs_slow_fx.zip"),
    Asset("ANIM", "anim/cac_chicken_egg_impact_fx.zip"),
}

local function AnimName(inst, anim, overridelevel)
    return string.format("slow_%s_%s_%d", anim, inst._size, overridelevel or inst._level)
end

local function StartFX(inst, target, delay)
    if inst._inittask and target and target:IsValid() then
        inst._inittask:Cancel()

        if delay then
            inst._inittask = inst:DoTaskInTime(delay, StartFX, target)
        else
            inst._inittask = nil
            inst._size = (target:HasTag("smallcreature") and "small")
            or (target:HasTag("largecreature") and "large") or "med"

            inst.AnimState:PlayAnimation(AnimName(inst, "pre", 1))
            inst.AnimState:PushAnimation(AnimName(inst, "loop"))
        end
    end
end

local function SetFXLevel(inst, level)
    if not inst.killed and inst._level ~= level then
        inst._level = level

        if not inst._inittask then
            inst.AnimState:PlayAnimation(AnimName(inst, "loop"), true)
            inst.AnimState:SetFrame(math.random(inst.AnimState:GetCurrentAnimationLength()) - 1)
        end
    end
end

local function KillFX(inst)
    if inst._inittask then
        inst:Remove()
    elseif not inst.killed then
        inst.killed = true
        inst.AnimState:PlayAnimation(AnimName(inst, "pst"))
        inst:DoTaskInTime(inst.AnimState:GetCurrentAnimationLength(), inst.Remove)
    end
end

local function fxfn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()

    inst.AnimState:SetBank("cac_chicken_eggs_large")
    inst.AnimState:SetBuild("cac_chicken_eggs_large")
    inst.AnimState:PlayAnimation("used")

    inst:AddTag("FX")
    inst:AddTag("NOCLICK")

    inst.persists = false

    inst:ListenForEvent("animover", inst.Remove)

    return inst
end

local function fx2fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()

    inst.AnimState:SetBank("cac_chicken_eggs_large")
    inst.AnimState:SetBuild("cac_chicken_eggs_large")
    inst.AnimState:PlayAnimation("used_cracked")

    inst:AddTag("FX")
    inst:AddTag("NOCLICK")

    inst.persists = false

    inst:ListenForEvent("animover", inst.Remove)

    return inst
end

local function slowfn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()

    inst.AnimState:SetAddColour(0.9, 0.85, 0.7, 0)

    inst.AnimState:SetBank("cac_chicken_eggs_slow_fx")
    inst.AnimState:SetBuild("cac_chicken_eggs_slow_fx")
    inst.AnimState:SetFinalOffset(7)

    inst:AddTag("FX")
    inst:AddTag("NOCLICK")

    inst._level = 1
    inst._inittask = inst:DoTaskInTime(0, inst.Remove)
    inst.StartFX = StartFX
    inst.SetFXLevel = SetFXLevel
    inst.KillFX = KillFX

    inst.persists = false

    return inst
end

local function impactfn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()

    inst.AnimState:SetScale(.4, .4, .4)

    inst.AnimState:SetBank("cac_chicken_egg_impact_fx")
    inst.AnimState:SetBuild("cac_chicken_egg_impact_fx")
    inst.AnimState:PlayAnimation("pop")

    inst:AddTag("FX")

    inst.persists = false

    inst:ListenForEvent("animover", inst.Remove)

    return inst
end

return Prefab("cac_chicken_egg_fx", fxfn,     assets),
Prefab("cac_chicken_egg_slow_fx",   slowfn,   assets),
Prefab("cac_chicken_egg_impact_fx", impactfn, assets),
Prefab("cac_chicken_egg_crack_fx", impactfn, assets)