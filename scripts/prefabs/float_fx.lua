-- Code from [API] Floatable Items by mathem99.
-- Source: https://steamcommunity.com/sharedfiles/filedetails/?id=3063944835
local assets =
{
    Asset("ANIM", "anim/float_fx.zip"),
}

local prefabs = {}

local function common_fn(is_front)
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()

    inst.AnimState:SetBuild("float_fx")
    inst.AnimState:SetLayer(LAYER_WORLD_BACKGROUND)

    inst:AddTag("FX")
    inst:AddTag("NOBLOCK")

    inst.persists = false

    if is_front then
        inst.AnimState:SetBank("float_front")
        inst.AnimState:SetSortOrder(2)
        inst.AnimState:PlayAnimation("idle_front_small", true)
    else
        inst.AnimState:SetBank("float_back")
        inst.AnimState:SetSortOrder(0)
        inst.AnimState:PlayAnimation("idle_back_small", true)
    end

    return inst
end

local function front_fn()
    return common_fn(true)
end

local function back_fn()
    return common_fn(false)
end

return Prefab("float_fx_front", front_fn, assets, prefabs),
Prefab("float_fx_back", back_fn, assets, prefabs)