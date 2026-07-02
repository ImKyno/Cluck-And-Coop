require("stategraphs/SGchickenwild")
require("stategraphs/SGchickencoop")

local chicken_wild_brain = require("brains/cac_chickenwildbrain")
local chicken_coop_brain = require("brains/cac_chickencoopbrain")

local assets =
{
    Asset("ANIM", "anim/cac_chicken.zip"),
    Asset("ANIM", "anim/cac_chicken_coop_1_build.zip"),
    Asset("ANIM", "anim/cac_chicken_coop_2_build.zip"),
    Asset("ANIM", "anim/cac_chicken_coop_3_build.zip"),

    Asset("IMAGE", "images/inventoryimages/cac_inventoryimages.tex"),
    Asset("ATLAS", "images/inventoryimages/cac_inventoryimages.xml"),
    Asset("ATLAS_BUILD", "images/inventoryimages/cac_inventoryimages.xml", 256),
}

local prefabs =
{
    "drumstick",
    "drumstick_cooked",
    "goose_feather",
}

local sounds =
{
    scream 	= "dontstarve_DLC001/creatures/buzzard/hurt",
    hurt 	= "dontstarve_DLC001/creatures/buzzard/hurt",
    hit     = "dontstarve_DLC001/creatures/buzzard/hurt",
}

SetSharedLootTable("cac_chicken",
{
    { "drumstick",     1.00 },
    { "drumstick",     0.50 },
    { "goose_feather", 1.00 },
    { "goose_feather", 0.33 },
})

SetSharedLootTable("cac_chicken_coop",
{
    { "drumstick",     1.00 },
    { "drumstick",     1.00 },
    { "goose_feather", 1.00 },
    { "goose_feather", 0.50 },
})

local CHICKEN_COOP_VARIANTS =
{
    {
        build = "cac_chicken",
        icon  = "cac_chicken",
    },
    {
        build = "cac_chicken_coop_1_build",
        icon  = "cac_chicken_coop_1",
    },

    {
        build = "cac_chicken_coop_2_build",
        icon  = "cac_chicken_coop_2",
    },

    {
        build = "cac_chicken_coop_3_build",
        icon  = "cac_chicken_coop_3",
    },
}

local function PickRandomChickenCoopVariant()
    return CHICKEN_COOP_VARIANTS[math.random(#CHICKEN_COOP_VARIANTS)]
end

local function ApplyChickenCoopVariant(inst, variant)
    inst.AnimState:AddOverrideBuild(variant.build)

    if inst.components.inventoryitem ~= nil then
        inst.components.inventoryitem:ChangeImageName(variant.icon)
    end

    inst._color_build = variant.build
    inst._icon_name = variant.icon
end

local function SetHome(inst)
    inst.components.knownlocations:RememberLocation("home", inst:GetPosition())
end

local function OnCooked(inst, cooker, chef)
    inst.SoundEmitter:PlaySound("dontstarve_DLC001/creatures/buzzard/hurt")
end

local function OnPickUp(inst)
    inst:ClearBufferedAction()

    if inst._color_build and inst._icon_name then
        ApplyChickenCoopVariant(inst,
        {
            build = inst._color_build,
            icon = inst._icon_name,
        })
    end

    if inst:HasTag("chicken_wild") then
        inst:PushEvent("detachchild") -- No longer part of the spawner.
    end
end

local function OnDropped(inst)
    if inst._color_build and inst._icon_name then
        ApplyChickenCoopVariant(inst,
        {
            build = inst._color_build,
            icon = inst._icon_name,
        })
    end

    if not GetClockPhase("day") and inst.components.sleeper ~= nil then
        inst.components.sleeper:GoToSleep()
    end
end

local function OnSleep(inst)
    if inst.components.inventoryitem ~= nil then
        inst.components.inventoryitem.canbepickedup = true
    end
end

local function OnWakeUp(inst)
    if inst.components.inventoryitem ~= nil then
        inst.components.inventoryitem.canbepickedup = false
    end
end

local function OnDeath(inst, data)
    local owner = inst.components.inventoryitem:GetGrandOwner()

    if inst.components.lootdropper ~= nil and owner ~= nil then
        local loots = inst.components.lootdropper:GenerateLoot()
        inst:Remove()

        for k, v in pairs(loots) do
            local loot = SpawnPrefab(v)

            if owner.components.inventory ~= nil then
                owner.components.inventory:GiveItem(loot)
            end
        end
    end
end

local function CanSleep(inst)
    local watchlight = inst.LightWatcher ~= nil or (inst.components.sleeper and inst.components.sleeper.watchlight)

    if inst:HasTag("chicken_coop") then
        return DefaultSleepTest(inst)
    else
        return not IsCaveWorld() and GetClockPhase("night")
        or (IsCaveWorld() and GetClockPhase("night") and (not watchlight or not inst:IsInLight()))
    end
end

local function CanSpawnEgg(inst)
    if inst.components.inventoryitem ~= nil and inst.components.inventoryitem:IsHeld()
    or inst.components.sleeper ~= nil and inst.components.sleeper:IsAsleep()
    or inst.components.freezable ~= nil and inst.components.freezable:IsFrozen() then
        return false
    else
        return true
    end
end

local function OnEat(inst, food)
    if inst.components.perishable ~= nil then
        inst.components.perishable:SetPercent(1)
    end

    if inst:HasTag("chicken_coop") then
        if inst._has_eaten_today then
            return
        end

        if food ~= nil and food.components.edible ~= nil then
            if food.components.edible.foodtype == "SEEDS" or food:HasTag("chickenfood") then
                inst._has_eaten_today = true
            end
        end
    elseif inst:HasTag("chicken_wild") and math.random() < TUNING.CAC_CHICKEN_LAYEGG_CHANCE then
        if food ~= nil and food.components.edible ~= nil then
            if food.components.edible.foodtype == "SEEDS" or food:HasTag("chickenfood") then
                if inst.components.playerprox ~= nil and inst.components.playerprox:IsPlayerClose() then
                    -- Only lay egg if someone is nearby.
                    inst:PushEvent("lay_egg")
                end
            end
        end
    end
end

local function SetTrapData(inst)
    local data = {}

    if inst.components.named ~= nil then
        data.named = { name = inst.components.named.name }
    end

    if inst:HasTag("chicken_coop") then
        data.chicken_variant =
        {
            build = inst._color_build,
            icon = inst._icon_name,
        }

        if inst._has_eaten_today then
            data.has_eaten_today = true
        end
    end

    return data
end

local function RestoreDataFromTrap(inst, data)
    if data == nil then
        return
    end

    if data.named ~= nil and inst.components.named ~= nil then
        inst.components.named:SetName(data.named.name)
    end

    if inst:HasTag("chicken_coop") then
        if data.chicken_variant ~= nil then
            inst._color_build = data.chicken_variant.build
            inst._icon_name = data.chicken_variant.icon

            inst:DoTaskInTime(0, function()
                ApplyChickenCoopVariant(inst, data.chicken_variant)
            end)
        end

        inst._has_eaten_today = data.has_eaten_today or false
    end
end

local function GetStatus(inst, viewer)
    return (inst:HasTag("chicken_coop") and "COOP") or "GENERIC"
end

local function OnSave(inst, data)
    data.chicken_variant =
    {
        build = inst._color_build,
        icon = inst._icon_name,
    }

    if inst._has_eaten_today then
        data.has_eaten_today = true
    end
end

local function OnLoad(inst, data)
    if data ~= nil then
        if data.chicken_variant then
            ApplyChickenCoopVariant(inst, data.chicken_variant)
        end

        inst._has_eaten_today = data.has_eaten_today or false
    end
end

local function commonfn(bank, build, loottable)
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddPhysics()

    local shadow = inst.entity:AddDynamicShadow()
    shadow:SetSize(1, 0.75)

    inst.Transform:SetFourFaced()
    MakeCharacterPhysics(inst, 100, .5)

    inst.AnimState:SetScale(.9, .9, .9)

    inst.AnimState:SetBank(bank)
    inst.AnimState:SetBuild(build)
    inst.AnimState:PlayAnimation("idle", true)

    inst:AddTag("prey")
    inst:AddTag("animal")
    inst:AddTag("nosteal")
    inst:AddTag("chicken")
    inst:AddTag("cookable")
    inst:AddTag("canbetrapped")
    inst:AddTag("smallcreature")

    inst.sounds = sounds
    inst.settrapdata = SetTrapData
    inst.restoredatafromtrap = RestoreDataFromTrap

    inst:AddComponent("inventory")
    inst:AddComponent("knownlocations")
    inst:AddComponent("homeseeker")

    inst:AddComponent("inspectable")
    inst.components.inspectable.getstatus = GetStatus

    inst:AddComponent("sleeper")
    inst.components.sleeper:SetSleepTest(CanSleep)

    inst:AddComponent("lootdropper")
    inst.components.lootdropper:SetChanceLootTable(loottable)

    inst:AddComponent("combat")
    inst.components.combat.hiteffectsymbol = "chest"

    inst:AddComponent("cookable")
    inst.components.cookable.product = "drumstick_cooked"
    inst.components.cookable:SetOnCookedFn(OnCooked)

    inst:AddComponent("health")
    inst.components.health:SetMaxHealth(TUNING.CAC_CHICKEN_HEALTH)
    inst.components.health.murdersound = "dontstarve_DLC001/creatures/buzzard/hurt"
    inst.components.health:StartRegen(5, 8)

    inst:AddComponent("locomotor")
    inst.components.locomotor.runspeed = TUNING.CAC_CHICKEN_RUNSPEED

    inst:AddComponent("eater")
    inst.components.eater:SetBird()

    inst:AddComponent("inventoryitem")
    inst.components.inventoryitem.nobounce = true
    inst.components.inventoryitem.longpickup = true
    inst.components.inventoryitem.canbepickedup = false

    inst:ListenForEvent("onputininventory", OnPickUp)
    inst:ListenForEvent("ondropped", OnDropped)
    inst:ListenForEvent("gotosleep", OnSleep)
    inst:ListenForEvent("onwakeup", OnWakeUp)
    inst:ListenForEvent("ondeath", OnDeath)

    MakeFeedablePet(inst, TUNING.TOTAL_DAY_TIME * 2, OnPickUp, OnDropped)
    MakeSmallBurnableCharacter(inst, "body")
    MakeTinyFreezableCharacter(inst, "chest")

    return inst
end

local function chicken_wild()
    local inst = commonfn("cac_chicken", "cac_chicken", "cac_chicken")

    inst:AddTag("chicken_wild")

    inst:SetBrain(chicken_wild_brain)
    inst:SetStateGraph("SGchickenwild")

    if inst.components.eater ~= nil then
        inst.components.eater:SetOnEatFn(OnEat)
    end

    inst:AddComponent("playerprox")
    inst.components.playerprox:SetOnPlayerNear(CanSpawnEgg)
    inst.components.playerprox:SetDist(6, 40)

    inst:DoTaskInTime(0, SetHome)

    return inst
end

local function chicken_coop()
    local inst = commonfn("cac_chicken", "cac_chicken", "cac_chicken_coop")

    inst:AddTag("chicken_coop")

    inst._has_eaten_today = false
    inst._has_food_buffered = false

    inst:SetBrain(chicken_coop_brain)
    inst:SetStateGraph("SGchickencoop")

    if inst.components.inspectable ~= nil then
        inst.components.inspectable.nameoverride = "CAC_CHICKEN"
    end

    if inst.components.eater ~= nil then
        inst.components.eater:SetOnEatFn(OnEat)
    end

    inst:AddComponent("named")
    inst.components.named.possiblenames = STRINGS.CAC_CHICKEN_NAMES
    inst.components.named:PickNewName()

    inst:DoTaskInTime(0, function()
        if inst._color_build == nil or inst._icon_name == nil then
            local variant = PickRandomChickenCoopVariant()
            ApplyChickenCoopVariant(inst, variant)
        else
            ApplyChickenCoopVariant(inst,
            {
                build = inst._color_build,
                icon = inst._icon_name,
            })
        end
    end)

    inst.OnSave = OnSave
    inst.OnLoad = OnLoad

    return inst
end

return Prefab("cac_chicken", chicken_wild, assets, prefabs),
Prefab("cac_chicken_coop", chicken_coop, assets, prefabs)