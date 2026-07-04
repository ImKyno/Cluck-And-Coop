require("prefabutil")

local assets =
{
    Asset("ANIM", "anim/mealgrinder.zip"),

    Asset("IMAGE", "images/inventoryimages/cac_inventoryimages.tex"),
    Asset("ATLAS", "images/inventoryimages/cac_inventoryimages.xml"),
    Asset("ATLAS_BUILD", "images/inventoryimages/cac_inventoryimages.xml", 256),

    Asset("IMAGE", "images/minimapimages/cac_minimapimages.tex"),
    Asset("ATLAS", "images/minimapimages/cac_minimapimages.xml"),

    Asset("SOUNDPACKAGE", "sound/cac_sounds.fev"),
    Asset("SOUND", "sound/cac_sounds.fsb"),
}

local function OnHammered(inst, worker)
    if inst.components.lootdropper ~= nil then
        inst.components.lootdropper:DropLoot()
    end

    SpawnPrefab("collapse_small").Transform:SetPosition(inst.Transform:GetWorldPosition())
    inst.SoundEmitter:PlaySound("dontstarve/common/destroy_stone")

    inst:Remove()
end

local function OnHit(inst, worker)
    inst.AnimState:PlayAnimation("idle")
    inst.AnimState:PushAnimation("idle")
end

local function OnTurnOff(inst)
    if inst.components.prototyper ~= nil then
        inst.components.prototyper.on = false
    end

    inst.AnimState:PlayAnimation("idle", true)
    inst.SoundEmitter:KillSound("mealing")
end

local function OnTurnOn(inst)
    if inst.components.prototyper ~= nil then
        inst.components.prototyper.on = true
    end

    inst.AnimState:PlayAnimation("proximity_loop", true)
    inst.SoundEmitter:PlaySound("cac_sounds/common/mealgrinder/active", "mealing") -- CUSTOM SOUND
end

local function OnBuilt(inst)
    inst.AnimState:PushAnimation("place")
end

local function fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()

    local minimap = inst.entity:AddMiniMapEntity()
    minimap:SetIcon("mealgrinder.tex")

    MakeObstaclePhysics(inst, .5)

    inst.AnimState:SetBank("mealgrinder")
    inst.AnimState:SetBuild("mealgrinder")
    inst.AnimState:PlayAnimation("idle")

    inst:AddTag("structure")
    inst:AddTag("prototyper")
    inst:AddTag("mealgrinder")

    inst:AddComponent("lootdropper")
    inst:AddComponent("inspectable")

    inst:AddComponent("prototyper")
    inst.components.prototyper.onturnon = OnTurnOn
    inst.components.prototyper.onturnoff = OnTurnOff
    inst.components.prototyper.trees = TUNING.PROTOTYPER_TREES.MEALING

    inst:AddComponent("workable")
    inst.components.workable:SetWorkAction(ACTIONS.HAMMER)
    inst.components.workable:SetOnFinishCallback(OnHammered)
    inst.components.workable:SetOnWorkCallback(OnHit)
    inst.components.workable:SetWorkLeft(4)

    inst:ListenForEvent("onbuilt", OnBuilt)

    return inst
end

return Prefab("mealgrinder", fn, assets),
MakePlacer("mealgrinder_placer", "mealgrinder", "mealgrinder", "idle")