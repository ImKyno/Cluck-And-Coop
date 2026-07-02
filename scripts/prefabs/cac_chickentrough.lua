require("prefabutil")

local assets =
{
    Asset("ANIM", "anim/cac_chickentrough.zip"),

    Asset("SOUNDPACKAGE", "sound/cac_sounds.fev"),
    Asset("SOUND", "sound/cac_sounds.fsb"),
}

local prefabs =
{
    "collapse_small",
}

local function OnHammered(inst, worker)
    if inst.components.burnable ~= nil and inst.components.burnable:IsBurning() then
        inst.components.burnable:Extinguish()
    end

    if inst.components.lootdropper ~= nil then
        inst.components.lootdropper:DropLoot()
    end

    local fx = SpawnPrefab("collapse_small")
    fx.Transform:SetPosition(inst.Transform:GetWorldPosition())
    
    inst.SoundEmitter:PlaySound("dontstarve/common/destroy_wood")

    inst:Remove()
end

local function OnHit(inst)
    if not inst:HasTag("burnt") then
        inst.AnimState:PlayAnimation("hit")
    end
end

local function UpdateFoodSymbol(inst)
    if inst and not inst:HasTag("burnt") then
        local fueled = inst.components.fueled

        if not fueled or fueled.maxfuel <= 0 then
            inst.AnimState:Hide("food")
            return
        end

        local percent = fueled.currentfuel / fueled.maxfuel

        if percent <= 0 then
            inst.AnimState:Hide("food")
        else
            inst.AnimState:Show("food")

            if percent <= 0.20 then
                inst.AnimState:OverrideSymbol("food", "cac_chickentrough", "food2")
            elseif percent <= 0.50 then
                inst.AnimState:OverrideSymbol("food", "cac_chickentrough", "food1")
            else
                inst.AnimState:OverrideSymbol("food", "cac_chickentrough", "food")
            end
        end
    end
end

local function OnInteract(inst)
    inst:DoTaskInTime(0, function() -- Delay to sync with chickens eating.
        if not inst:HasTag("burnt") then
            inst.AnimState:PlayAnimation("interact")
            inst.AnimState:PushAnimation("idle", true)

            inst.SoundEmitter:PlaySound("dontstarve/wilson/pickup_reeds")

            UpdateFoodSymbol(inst)
        end
    end)
end

local function OnAddFuel(inst)
    if not inst:HasTag("burnt") then
        OnInteract(inst)
        UpdateFoodSymbol(inst)
    end
end

local function OnFuelEmpty(inst)
    UpdateFoodSymbol(inst)
end

local function OnFuelSectionChange(old, new, inst)
    UpdateFoodSymbol(inst)
end

local function OnBuilt(inst, data)
    inst.AnimState:PlayAnimation("place")
    inst.AnimState:PushAnimation("idle", true)

    inst.SoundEmitter:PlaySound("cac_sounds/common/chickentrough/place") -- CUSTOM SOUND
end

local function GetStatus(inst, viewer)
    return (inst:HasTag("burnt") and "BURNT")
    or (inst.components.burnable:IsBurning() and "BURNT")
    or (inst.components.fueled:IsEmpty() and "EMPTY")
    or (inst.components.fueled.currentfuel / inst.components.fueled.maxfuel <= 0.20 and "FUEL_LOW")
    or (inst.components.fueled.currentfuel / inst.components.fueled.maxfuel <= 0.50 and "FUEL_MED")
    or (inst.components.fueled.currentfuel / inst.components.fueled.maxfuel <= 0.70 and "FUEL_HIGH")
    or "GENERIC"
end

local function OnSave(inst, data)
    if inst:HasTag("burnt") or (inst.components.burnable ~= nil and inst.components.burnable:IsBurning()) then
        data.burnt = true
    end
end

local function OnLoad(inst, data)
    if data ~= nil and data.burnt and inst.components.burnable ~= nil and inst.components.burnable.onburnt ~= nil then
        inst.components.burnable.onburnt(inst)
    end

    UpdateFoodSymbol(inst)
end

local function fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()

    local minimap = inst.entity:AddMiniMapEntity()
    minimap:SetIcon("cac_chickentrough.tex")

    MakeObstaclePhysics(inst, 1)

    inst.AnimState:SetScale(1.1, 1.1, 1.1)

    inst.AnimState:SetBank("cac_chickentrough")
    inst.AnimState:SetBuild("cac_chickentrough")
    inst.AnimState:PlayAnimation("idle", true)

    UpdateFoodSymbol(inst)

    inst:AddTag("structure")
    inst:AddTag("chickentrough")

    inst:AddComponent("lootdropper")

    inst:AddComponent("inspectable")
    inst.components.inspectable.getstatus = GetStatus

    inst:AddComponent("workable")
    inst.components.workable:SetWorkAction(ACTIONS.HAMMER)
    inst.components.workable:SetOnFinishCallback(OnHammered)
    inst.components.workable:SetOnWorkCallback(OnHit)
    inst.components.workable:SetWorkLeft(4)

    inst:AddComponent("fueled")
    inst.components.fueled.accepting = true
    inst.components.fueled.fueltype = "CHICKENFOOD"
    inst.components.fueled.ontakefuelfn = OnAddFuel
    inst.components.fueled:SetDepletedFn(OnFuelEmpty)
    inst.components.fueled:SetSectionCallback(OnFuelSectionChange)
    inst.components.fueled.maxfuel = TUNING.CAC_CHICKENTROUGH_FUEL_MAX
    inst.components.fueled:InitializeFuelLevel(TUNING.CAC_CHICKENTROUGH_FUEL_MAX)
    inst.components.fueled:SetSections(TUNING.CAC_CHICKENTROUGH_SECTIONS)

    inst:ListenForEvent("onbuilt", OnBuilt)
    inst:ListenForEvent("onfeed", OnInteract)

    MakeSnowCovered(inst)
    MakeLargeBurnable(inst, nil, nil, true)
    MakeLargePropagator(inst)

    inst.OnSave = OnSave
    inst.OnLoad = OnLoad

    return inst
end

return Prefab("cac_chickentrough", fn, assets, prefabs),
MakePlacer("cac_chickentrough_placer", "cac_chickentrough", "cac_chickentrough", "idle", false, nil, nil, 1.1)