require("prefabutil")

local assets =
{
    Asset("ANIM", "anim/cac_chickencoop.zip"),

    Asset("IMAGE", "images/inventoryimages/cac_inventoryimages.tex"),
    Asset("ATLAS", "images/inventoryimages/cac_inventoryimages.xml"),
    Asset("ATLAS_BUILD", "images/inventoryimages/cac_inventoryimages.xml", 256),

    Asset("IMAGE", "images/minimapimages/cac_minimapimages.tex"),
    Asset("ATLAS", "images/minimapimages/cac_minimapimages.xml"),

    Asset("SOUNDPACKAGE", "sound/cac_sounds.fev"),
    Asset("SOUND", "sound/cac_sounds.fsb"),
}

local prefabs =
{
    "collapse_small",
    "spawn_puff",

    "cac_chicken_coop",
    "cac_chicken_egg",
    "cac_chicken_egg_large",
}

local EGG_STAGES =
{
    [1] = { "egg", "egg2"  },
    [2] = { "egg3", "egg4" },
    [3] = { "egg5", "egg6" },
}

local function TurnChickenWild(chicken)
    if chicken ~= nil and chicken:IsValid() and chicken:HasTag("chicken_coop") then
        local x, y, z = chicken.Transform:GetWorldPosition()

        chicken:DoTaskInTime(1 + math.random(), function()
            local wild = SpawnPrefab("cac_chicken")
            wild.Transform:SetPosition(x, y, z)

            local fx = SpawnPrefab("small_puff")
            fx.Transform:SetPosition(x, y, z)

            chicken:Remove()
        end)
    end
end

local function OnRemoveChickens(inst)
    if inst.components.childspawner ~= nil then
        for child in pairs(inst.components.childspawner.childrenoutside) do
            TurnChickenWild(child)
        end

        inst.components.childspawner.childrenoutside = {}
        inst.components.childspawner.numchildrenoutside = 0

        local inside = inst.components.childspawner.childreninside or 0

        for i = 1, inside do
            local x, y, z = inst.Transform:GetWorldPosition()

            local wild = SpawnPrefab("cac_chicken")
            wild.Transform:SetPosition(x, y, z)
        end
    end
end

local function GetNumChildren(inst)
    if inst.components.childspawner ~= nil then
        return (inst.components.childspawner.numchildrenoutside or 0) + (inst.components.childspawner.childreninside or 0)
    end

    return 0
end

local function OnHammered(inst, worker)
    if inst.components.burnable ~= nil and inst.components.burnable:IsBurning() then
        inst.components.burnable:Extinguish()
    end

    if inst.components.childspawner ~= nil then
        for child in pairs(inst.components.childspawner.childrenoutside) do
            TurnChickenWild(child)
        end

        inst.components.childspawner.childrenoutside = {}
        inst.components.childspawner.numchildrenoutside = 0

        local inside = inst.components.childspawner.childreninside or 0

        for i = 1, inside do
            local x, y, z = inst.Transform:GetWorldPosition()

            local wild = SpawnPrefab("cac_chicken")
            wild.Transform:SetPosition(x, y, z)
        end
    end

    -- Don't drop more chickens when hammered, e.g. 6 chickens (recipe + childspawner).
    if inst.components.lootdropper ~= nil then
        local loot = inst.components.lootdropper:GenerateLoot()
        local chickens = GetNumChildren(inst)

        --[[
        for i = #loot, 1, -1 do
            if loot[i] == "cac_chicken" and chickens > 0 then
                table.remove(loot, i)
                chickens = chickens - 1
            end
        end
        ]]--

        for i = #loot, 1, -1 do
            if loot[i] == "cac_chicken" then
                table.remove(loot, i)
            end
        end

        for _, prefab in ipairs(loot) do
            inst.components.lootdropper:SpawnLootPrefab(prefab)
        end
    end

    -- Ouugh, DS harvestable doesn't handle picker == nil.
    if inst.components.harvestable ~= nil then
        if inst.components.harvestable:CanBeHarvested() then
            local data = inst._egg_result or { small = 0, giant = 0 }

            for i = 1, (data.small or 0) do
                local egg1 = SpawnPrefab("cac_chicken_egg")
                LaunchAt(egg1, inst, nil, 1, 1)
            end

            for i = 1, (data.giant or 0) do
                local egg2 = SpawnPrefab("cac_chicken_egg_large")
                LaunchAt(egg2, inst, nil, 1, 1)
            end

            inst._egg_result = { small = 0, giant = 0 }
        end
    end

    local fx = SpawnPrefab("collapse_small")
    fx.Transform:SetPosition(inst.Transform:GetWorldPosition())
    
    inst.SoundEmitter:PlaySound("dontstarve/common/destroy_wood")

    inst:Remove()
end

local function OnHit(inst, worker)
    if not inst:HasTag("burnt") then
        inst.AnimState:PlayAnimation("hit")
        inst.AnimState:PushAnimation("idle", true)
    end
end

local function CanStartGrowing(inst)
    return not inst:HasTag("burnt")
    and inst.components.harvestable
    and not GetWorldSeason("winter", "wet", "humid")
    and (inst.components.childspawner and GetNumChildren(inst) > 0)
end

local function StopSpawning(inst)
    if inst.components.harvestable ~= nil and inst.components.harvestable.growtime ~= nil then
        inst.components.harvestable:PauseGrowing()
    end

    if inst.components.childspawner ~= nil then
        inst.components.childspawner:StopSpawning()
    end
end

local function StartSpawning(inst)
    if CanStartGrowing(inst) and inst.components.harvestable.growtime then
        inst.components.harvestable:StartGrowing()
    end

    if inst.components.childspawner ~= nil then
        inst.components.childspawner:StartSpawning()
    end
end

local function OnVacate(inst)
    if not GetClockPhase("day") then
        StopSpawning(inst)
    elseif not (GetWorldSeason("winter", "wet", "humid") or inst:HasTag("burnt")) then
        StartSpawning(inst)
    end
end

local function OnEnterLight(inst)
    if not (GetWorldSeason("winter", "wet", "humid") or inst:HasTag("burnt")) and GetClockPhase("day") then
        StartSpawning(inst)
    end
end

local function OnEnterDark(inst)
    StopSpawning(inst)
end

local function OnRefreshEggs(inst)
    if inst:HasTag("burnt") then
        return
    end

    local count = 0

    if inst._egg_result ~= nil then
        count = (inst._egg_result.small or 0) + (inst._egg_result.giant or 0)
    end

    inst.AnimState:PlayAnimation("idle", true)

    for _, stage in pairs(EGG_STAGES) do
        for _, symbol in ipairs(stage) do
            inst.AnimState:Hide(symbol)
        end
    end

    for i = 1, math.min(count, #EGG_STAGES) do
        for _, symbol in ipairs(EGG_STAGES[i]) do
            inst.AnimState:Show(symbol)
        end
    end
end

local function OnHarvest(inst, picker, produce)
    if not inst:HasTag("burnt") then
        local pos = Vector3(TheSim:GetScreenPos(inst.Transform:GetWorldPosition())) -- inst:GetPosition()
        local data = inst._egg_result or { small = 0, giant = 0 }

        if (data.small or 0) <= 0 and (data.giant or 0) <= 0 then
            return
        end

        inst._egg_result = { small = 0, giant = 0 }

        -- Helper function from cac_util.lua
        SpawnLootForPicker("cac_chicken_egg", data.small, picker, pos, inst)
        SpawnLootForPicker("cac_chicken_egg_large", data.giant, picker, pos, inst)

        if inst.components.harvestable ~= nil then
            inst.components.harvestable:SetGrowTime(nil)
            inst.components.harvestable.pausetime = nil
            inst.components.harvestable:StopGrowing()
        end

        OnRefreshEggs(inst)
    end
end

local function OnChildSpawn(inst, child)
    if not (GetWorldSeason("winter", "wet", "humid") or inst:HasTag("burnt")) then
        child.sg:GoToState("honk")
    end

    if inst._chicken_data ~= nil and #inst._chicken_data > 0 then
        local data = table.remove(inst._chicken_data, 1)

        if data.name ~= nil and child.components.named ~= nil then
            child.components.named:SetName(data.name)
        end

        if data.build ~= nil then
            child._color_build = data.build
            child.AnimState:AddOverrideBuild(data.build)
        end

        if data.icon ~= nil and child.components.inventoryitem ~= nil then
            child._icon_name = data.icon
            child.components.inventoryitem:ChangeImageName(data.icon)
        end
    end
end

local function OnChildGoingHome(inst, data)
    if inst:HasTag("burnt") or data.child == nil then
        return
    end

    local chicken = data.child

    inst._chicken_data = inst._chicken_data or {}

    table.insert(inst._chicken_data,
    {
        name = chicken.components.named ~= nil and chicken.components.named.name or nil,
        build = chicken._color_build,
        icon = chicken._icon_name,
    })

    if inst.components.harvestable ~= nil and chicken._has_eaten_today then
        inst._egg_result = inst._egg_result or { small = 0, giant = 0 }

        local total = (inst._egg_result.small or 0) + (inst._egg_result.giant or 0)

        if total >= 3 then
            return
        end

        if math.random() < TUNING.CAC_CHICKENCOOP_GIANT_EGG_CHANCE then
            inst._egg_result.giant = inst._egg_result.giant + 1
        else
            inst._egg_result.small = inst._egg_result.small + 1
        end

        inst.components.harvestable:Grow() -- Chickens needs to eat something first in order to produce eggs.

        inst.AnimState:PlayAnimation("pick")
        inst.SoundEmitter:PlaySound("cac_sounds/common/chickencoop/pop") -- CUSTOM SOUND
    end

    -- Destroy anything left inside their inventory for clean up.
    if chicken ~= nil and chicken.components.inventory ~= nil then
        for k, item in pairs(chicken.components.inventory.itemslots) do
            if item ~= nil then
                if TUNING.CAC_DEBUG_MODE then
                    print("Cluck And Coop Mod - Removed Item from Chicken Inventory:", item)
                end

                item:Remove()
            end
        end
    end

    chicken._has_eaten_today = false
    chicken._has_food_buffered = false
end

-- We need to simulate producing eggs while offscreen
-- because chickens will not eat anything thus no eggs count increase
-- to compensate for that it will take longer to produce something.
local function ProduceEggsAsleep(inst)
    if inst:IsAsleep()
    and not GetWorldSeason("winter", "wet", "humid")
    and not inst:HasTag("burnt") then
        if inst.components.childspawner == nil then
            return
        end

        local chickens = inst.components.childspawner.childreninside or 0

        if chickens <= 0 then
            return
        end

        inst._egg_result = inst._egg_result or { small = 0, giant = 0 }

        local total = (inst._egg_result.small or 0) + (inst._egg_result.giant or 0)

        if total >= 3 then
            return
        end

        if math.random() < TUNING.CAC_CHICKENCOOP_GIANT_EGG_CHANCE then
            inst._egg_result.giant = inst._egg_result.giant + 1
        else
            inst._egg_result.small = inst._egg_result.small + 1
        end

        if inst.components.harvestable ~= nil then
            inst.components.harvestable:Grow()
        end

        OnRefreshEggs(inst)
    end
end

local function OnIgnite(inst)
    if inst.components.childspawner ~= nil then
        inst.components.childspawner:ReleaseAllChildren()
        inst.components.childspawner:StopSpawning()
    end
end

local function OnEntityWake(inst)
    if inst._egg_task ~= nil then
        inst._egg_task:Cancel()
        inst._egg_task = nil
    end
end

local function OnEntitySleep(inst)
    if inst._egg_task ~= nil then
        inst._egg_task:Cancel()
        inst._egg_task = nil
    end

    inst._egg_task = inst:DoPeriodicTask(TUNING.CAC_CHICKENCOOP_GROWTIME, function(inst)
        if inst:HasTag("burnt")
        or GetWorldSeason("winter", "wet", "humid")
        or inst.components.childspawner == nil
        or (inst.components.childspawner.childreninside or 0) <= 0 then
            return
        end

        ProduceEggsAsleep(inst)
    end)
end

local function OnBuilt(inst)
    inst.AnimState:PlayAnimation("place")
    inst.AnimState:PushAnimation("idle", true)

    inst.SoundEmitter:PlaySound("dontstarve/common/craftable/rabbit_hutch")
end

local function GetStatus(inst, viewer)
    return (inst:HasTag("burnt") and "BURNT")
    or (inst.components.burnable:IsBurning() and "BURNT")
    or (inst.components.harvestable:CanBeHarvested() and "FULL")
    or "GENERIC"
end

local function OnSave(inst, data)
    if inst:HasTag("burnt") or (inst.components.burnable ~= nil and inst.components.burnable:IsBurning()) then
        data.burnt = true
    end

    if inst._chicken_data then
        data.chicken_data = inst._chicken_data
    end

    if inst._egg_result then
        data.egg_result = inst._egg_result
    end
end

local function OnLoad(inst, data)
    if data ~= nil then
        if data.chicken_data then
            inst._chicken_data = data.chicken_data
        end

        if data.egg_result then
            inst._egg_result = data.egg_result
        end

        if data.burnt then
            inst.components.burnable.onburnt(inst)
        else
            OnRefreshEggs(inst)
        end
    end
end

local function fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddLightWatcher()

    local minimap = inst.entity:AddMiniMapEntity()
    minimap:SetIcon("cac_chickencoop.tex")

    MakeObstaclePhysics(inst, .5)

    inst.AnimState:SetScale(1.2, 1.2, 1.2)

    inst.AnimState:SetBank("cac_chickencoop")
    inst.AnimState:SetBuild("cac_chickencoop")
    inst.AnimState:PlayAnimation("idle", true)

    inst:AddTag("structure")
    inst:AddTag("chickencoop")

    inst._chicken_data = nil
    inst._egg_result =
    {
        small = 0,
        giant = 0,
    }

    inst:AddComponent("lootdropper")

    inst:AddComponent("inspectable")
    inst.components.inspectable.getstatus = GetStatus

    inst:AddComponent("workable")
    inst.components.workable:SetWorkAction(ACTIONS.HAMMER)
    inst.components.workable:SetOnFinishCallback(OnHammered)
    inst.components.workable:SetOnWorkCallback(OnHit)
    inst.components.workable:SetWorkLeft(4)

    inst:AddComponent("harvestable")
    inst.components.harvestable:SetUp(nil, 3, nil, OnHarvest, OnRefreshEggs)

    inst:AddComponent("childspawner")
    inst.components.childspawner.childname = "cac_chicken_coop"
    inst.components.childspawner:SetSpawnedFn(OnChildSpawn)
    inst.components.childspawner:SetSpawnPeriod(TUNING.CAC_CHICKENCOOP_RELEASE_TIME)
    inst.components.childspawner:SetRegenPeriod(TUNING.CAC_CHICKENCOOP_REGEN_TIME)
    inst.components.childspawner:SetMaxChildren(TUNING.CAC_CHICKENCOOP_AMOUNT)

    if not TUNING.CAC_CHICKEN_ENABLED then
        inst.components.childspawner.childreninside = 0
    end

    OnRefreshEggs(inst)

    if GetClockPhase("day") and not GetWorldSeason("winter", "wet", "humid") then
        inst.components.childspawner:StartSpawning()
    end

    inst:ListenForEvent("daytime", function()
        OnVacate(inst)
    end, GetWorld())

    inst:ListenForEvent("dusktime", function()
        OnVacate(inst)
    end, GetWorld())

    inst:ListenForEvent("nighttime", function()
        OnVacate(inst)
    end, GetWorld())

    inst:ListenForEvent("onbuilt", OnBuilt)
    inst:ListenForEvent("onignite", OnIgnite)
    inst:ListenForEvent("enterlight", OnEnterLight)
    inst:ListenForEvent("enterdark", OnEnterDark)
    inst:ListenForEvent("childgoinghome", OnChildGoingHome)
    inst:ListenForEvent("onburnt", OnRemoveChickens)

    inst.OnSave = OnSave
    inst.OnLoad = OnLoad
    inst.OnEntityWake = OnEntityWake
    inst.OnEntitySleep = OnEntitySleep

    MakeLargeBurnable(inst, nil, nil, true)
    MakeLargePropagator(inst)
    MakeSnowCovered(inst)

    return inst
end

return Prefab("cac_chickencoop", fn, assets, prefabs),
MakePlacer("cac_chickencoop_placer", "cac_chickencoop", "cac_chickencoop", "idle", false, nil, nil, 1.2)