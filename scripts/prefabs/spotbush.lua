local assets =
{
    Asset("ANIM", "anim/cac_spotbush.zip"),

    Asset("IMAGE", "images/inventoryimages/cac_inventoryimages.tex"),
    Asset("ATLAS", "images/inventoryimages/cac_inventoryimages.xml"),
    Asset("ATLAS_BUILD", "images/inventoryimages/cac_inventoryimages.xml", 256),

    Asset("IMAGE", "images/minimapimages/cac_minimapimages.tex"),
    Asset("ATLAS", "images/minimapimages/cac_minimapimages.xml"),
}

local prefabs =
{
    "dug_spotbush",
    "spotsprig",
}

local function OnTransplant(inst)
    if inst.components.pickable ~= nil then
        inst.components.pickable:MakeEmpty()
    end

    inst.AnimState:PlayAnimation("empty")
end

local function OnRegen(inst)
    inst.AnimState:PlayAnimation("grow")
    inst.AnimState:PushAnimation("idle", true)

    inst.SoundEmitter:PlaySound("dontstarve/wilson/pickup_reeds")
end

local function OnMakeEmpty(inst)
    inst.AnimState:PlayAnimation("empty")
end

local function OnPicked(inst)
    inst.AnimState:PlayAnimation("picked")
end

local function OnDig(inst, worker)
    if inst.components.pickable ~= nil and inst.components.lootdropper ~= nil then
        local withered = inst.components.pickable.withered

        if inst.components.pickable:CanBePicked() then
            inst.components.lootdropper:SpawnLootPrefab(inst.components.pickable.product)
        end

        inst.components.lootdropper:SpawnLootPrefab(withered and "spotsprig" or "dug_spotbush")
    end

    inst:Remove()
end

local function GetStatus(inst, viewer)
    return (inst.components.burnable:IsBurning() and "BURNING")
    or (not inst.components.pickable:CanBePicked() and "PICKED")
    or "GENERIC"
end

local function fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()

    local minimap = inst.entity:AddMiniMapEntity()
    minimap:SetIcon("spotbush.tex")

    inst.AnimState:SetBank("cac_spotbush")
    inst.AnimState:SetBuild("cac_spotbush")
    inst.AnimState:PlayAnimation("idle", true)

    inst.AnimState:SetTime(math.random() * 2)

    local color = 0.75 + math.random() * 0.25
    inst.AnimState:SetMultColour(color, color, color, 1)

    inst:AddTag("plant")
    inst:AddTag("pickablechickenfood")

    inst:AddComponent("lootdropper")

    inst:AddComponent("inspectable")
    inst.components.inspectable.getstatus = GetStatus

    inst:AddComponent("workable")
    inst.components.workable:SetWorkAction(ACTIONS.DIG)
    inst.components.workable:SetOnFinishCallback(OnDig)
    inst.components.workable:SetWorkLeft(1)

    inst:AddComponent("pickable")
    inst.components.pickable.picksound = "dontstarve/wilson/pickup_reeds"
    inst.components.pickable:SetUp("spotsprig", TUNING.SPOTBUSH_GROWTIME)
    inst.components.pickable.onregenfn = OnRegen
    inst.components.pickable.onpickedfn = OnPicked
    inst.components.pickable.makeemptyfn = OnMakeEmpty
    inst.components.pickable.ontransplantfn = OnTransplant

    MakeNoGrowInWinter(inst)

    MakeMediumBurnable(inst)
    MakeSmallPropagator(inst)
    inst.components.burnable:MakeDragonflyBait(1)

    return inst
end

return Prefab("spotbush", fn, assets, prefabs)