local assets =
{
    Asset("ANIM", "anim/cac_wheatplant.zip"),

    Asset("IMAGE", "images/inventoryimages/cac_inventoryimages.tex"),
    Asset("ATLAS", "images/inventoryimages/cac_inventoryimages.xml"),
    Asset("ATLAS_BUILD", "images/inventoryimages/cac_inventoryimages.xml", 256),

    Asset("IMAGE", "images/minimapimages/cac_minimapimages.tex"),
    Asset("ATLAS", "images/minimapimages/cac_minimapimages.xml"),
}

local prefabs =
{
    "dug_wheatplant",
    "wheat",
}

local function OnTransplant(inst)
    if inst.components.pickable ~= nil then
        inst.components.pickable:MakeBarren()
    end
end

local function OnRegen(inst)
    inst.AnimState:PlayAnimation("grow")
    inst.AnimState:PushAnimation("idle", true)

    inst.SoundEmitter:PlaySound("dontstarve/wilson/pickup_reeds")
end

local function OnMakeEmpty(inst)
    if inst.components.pickable ~= nil and inst.components.pickable.withered
    or inst.AnimState:IsCurrentAnimation("idle_dead") then
        inst.AnimState:PlayAnimation("dead_to_empty")
        inst.AnimState:PushAnimation("picked")
    else
        inst.AnimState:PlayAnimation("picked")
    end
end

local function OnMakeBarren(inst)
    if inst.AnimState:IsCurrentAnimation("idle_dead") then
        return
    end

    if inst.components.pickable ~= nil and inst.components.pickable.withered then
        if not inst.components.pickable.hasbeenpicked then
            inst.AnimState:PlayAnimation("full_to_dead")
        else
            inst.AnimState:PlayAnimation("empty_to_dead")
        end

        inst.AnimState:PushAnimation("idle_dead")
    else
        inst.AnimState:PlayAnimation("idle_dead")
    end
end

local function OnPicked(inst)
    inst.AnimState:PlayAnimation("picking")

    if inst.components.pickable ~= nil and inst.components.pickable:IsBarren() then
        inst.AnimState:PushAnimation("empty_to_dead")
        inst.AnimState:PushAnimation("idle_dead", false)
    else
        inst.AnimState:PushAnimation("picked", false)
    end
end

local function OnDig(inst, worker)
    if inst.components.pickable ~= nil and inst.components.lootdropper ~= nil then
        local withered = inst.components.pickable.withered

        if inst.components.pickable:CanBePicked() then
            inst.components.lootdropper:SpawnLootPrefab(inst.components.pickable.product)
        end

        inst.components.lootdropper:SpawnLootPrefab(withered and "wheat" or "dug_wheatplant")
    end

    inst:Remove()
end

local function GetStatus(inst, viewer)
    return (inst.components.burnable:IsBurning() and "BURNING")
    or (inst.components.pickable:IsBarren() and "BARREN")
    or (not inst.components.pickable:CanBePicked() and "PICKED")
    or "GENERIC"
end

local function fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()

    local minimap = inst.entity:AddMiniMapEntity()
    minimap:SetIcon("wheatplant.tex")

    inst.AnimState:SetBank("cac_wheatplant")
    inst.AnimState:SetBuild("cac_wheatplant")
    inst.AnimState:PlayAnimation("idle", true)

    inst.AnimState:SetTime(math.random() * 2)

    local color = 0.75 + math.random() * 0.25
    inst.AnimState:SetMultColour(color, color, color, 1)

    inst:AddTag("plant")
    inst:AddTag("gustable")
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
    inst.components.pickable:SetUp("wheat", TUNING.WHEATPLANT_GROWTIME)
    inst.components.pickable.onregenfn = OnRegen
    inst.components.pickable.onpickedfn = OnPicked
    inst.components.pickable.makeemptyfn = OnMakeEmpty
    inst.components.pickable.makebarrenfn = OnMakeBarren
    inst.components.pickable.max_cycles = TUNING.WHEAPLANT_CYCLES
    inst.components.pickable.cycles_left = TUNING.WHEAPLANT_CYCLES
    inst.components.pickable.ontransplantfn = OnTransplant

    local variance = math.random() * 4 - 2
    inst.makewitherabletask = inst:DoTaskInTime(TUNING.WITHER_BUFFER_TIME + variance, function(inst)
        inst.components.pickable:MakeWitherable()
    end)

    MakeNoGrowInWinter(inst)
    MakePickableBlowInWindGust(inst, TUNING.WHEAPLANT_WINDBLOWN_SPEED, TUNING.WHEAPLANT_WINDBLOWN_FALL_CHANCE)

    MakeMediumBurnable(inst)
    MakeSmallPropagator(inst)
    inst.components.burnable:MakeDragonflyBait(1)

    return inst
end

return Prefab("wheatplant", fn, assets, prefabs)