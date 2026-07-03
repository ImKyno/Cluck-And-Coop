local assets =
{
    Asset("ANIM", "anim/cac_chicken_eggs.zip"),
    Asset("ANIM", "anim/cac_chicken_eggs_large.zip"),
    Asset("ANIM", "anim/cac_swap_chicken_eggs_large.zip"),

    Asset("SOUNDPACKAGE", "sound/cac_sounds.fev"),
    Asset("SOUND", "sound/cac_sounds.fsb"),
}

local projectile_assets =
{
    Asset("ANIM", "anim/cac_swap_chicken_eggs_large.zip"),

    Asset("SOUNDPACKAGE", "sound/cac_sounds.fev"),
    Asset("SOUND", "sound/cac_sounds.fsb"),
}

local prefabs =
{
    "reticule",

    "cac_chicken",
    "cac_chicken_egg_fx",
    "cac_chicken_egg_impact_fx",
}

local projectile_prefabs =
{
    "cac_chicken_egg_fx",
    "cac_chicken_egg_impact_fx",
}

local PROJECTILE_LAUNCH_OFFSET = Vector3(1.0, 8.0, 0)

local EGG_MUSTHAVE_TAGS  = { "_combat" }
local NO_TAGS_PLAYER     = { "INLIMBO", "FX", "NOCLICK", "DECOR", "notarget", "companion", "shadowminion", "player" }
local NO_TAGS_CHICKENEGG = { "INLIMBO", "FX", "NOCLICK", "DECOR", "notarget", "companion", "shadowminion", "chicken" }

local function RefreshEggs(inst)
    local stacksize = inst.components.stackable ~= nil and inst.components.stackable:StackSize() or 1
    local x, y, z = inst.Transform:GetWorldPosition()

    if stacksize >= 30 then
        inst.components.inventoryitem:ChangeImageName("cac_chicken_egg_stack3")
    elseif stacksize >= 20 then
        inst.components.inventoryitem:ChangeImageName("cac_chicken_egg_stack2")
    elseif stacksize >= 10 then
        inst.components.inventoryitem:ChangeImageName("cac_chicken_egg_stack1")
    else
        inst.components.inventoryitem:ChangeImageName("cac_chicken_egg")
    end

    inst.AnimState:ClearOverrideSymbol("egg1")

    if stacksize >= 30 then
        if inst:GetIsOnWater(x, y, z) then
            inst.AnimState:PlayAnimation("stack3_water", true)
        else
            inst.AnimState:PlayAnimation("stack3", true)
        end

        inst._eggstyle = nil
        return
    elseif stacksize >= 20 then
        if inst:GetIsOnWater(x, y, z) then
            inst.AnimState:PlayAnimation("stack2_water", true)
        else
            inst.AnimState:PlayAnimation("stack2", true)
        end

        inst._eggstyle = nil
        return
    elseif stacksize >= 10 then
        if inst:GetIsOnWater(x, y, z) then
            inst.AnimState:PlayAnimation("stack1_water", true)
        else
            inst.AnimState:PlayAnimation("stack1", true)
        end

        inst._eggstyle = nil
        return
    end

    if inst:GetIsOnWater(x, y, z) then
        inst.AnimState:PlayAnimation("idle_water", true)
    else
        inst.AnimState:PlayAnimation("idle", true)
    end

    if inst._eggstyle == nil then
        inst._eggstyle = math.random(1, 5)
    end

    inst.AnimState:OverrideSymbol("egg1", "cac_chicken_eggs", "egg"..inst._eggstyle)
end

local function OnHitLand(inst)
    RefreshEggs(inst)
end

local function OnHitWater(inst)
    RefreshEggs(inst)
end

local function GetLargeEggImage(style)
    return style == 1 and "cac_chicken_egg_large" or "cac_chicken_egg_large"..style
end

local function RefreshLargeEggs(inst)
    local x, y, z = inst.Transform:GetWorldPosition()

    inst.AnimState:ClearOverrideSymbol("egg1")

    if inst._eggstyle == nil then
        inst._eggstyle = math.random(1, 5)
    end

    inst.AnimState:OverrideSymbol("egg1", "cac_chicken_eggs_large", "egg"..inst._eggstyle)

    if inst:GetIsOnWater(x, y, z) then
        inst.AnimState:PlayAnimation("idle_water", true)
    else
        inst.AnimState:PlayAnimation("idle", true)
    end

    if inst.components.inventoryitem ~= nil then
        inst.components.inventoryitem:ChangeImageName(GetLargeEggImage(inst._eggstyle))
    end
end

local function OnHitLandLarge(inst)
    RefreshLargeEggs(inst)
end

local function OnHitWaterLarge(inst)
    RefreshLargeEggs(inst)
end

local function OnHitLandCracked(inst)
    inst.AnimState:PlayAnimation("idle_happy", true)
end

local function OnHitWaterCracked(inst)
    inst.AnimState:PlayAnimation("idle_water", true)
end

-- Throwable thingamobob.
local function OnEquip(inst, owner)
    local style = inst._eggstyle or 1
    local symbol = "cac_swap_chicken_eggs_large"..style

    owner.AnimState:OverrideSymbol("swap_object", "cac_swap_chicken_eggs_large", symbol)

    owner.AnimState:Show("ARM_carry")
    owner.AnimState:Hide("ARM_normal")
end

local function OnUnequip(inst, owner)
    owner.AnimState:Hide("ARM_carry")
    owner.AnimState:Show("ARM_normal")
end

local function ShouldNotAggro(attacker, target)
    local targets_target = target.components.combat ~= nil and target.components.combat.target or nil

    return targets_target ~= nil and targets_target:IsValid()
    and targets_target ~= attacker and attacker ~= nil and attacker:IsValid()
    and (GetTime() - target.components.combat.lastwasattackedbytargettime) < 4
    and (targets_target.components.health ~= nil and not targets_target.components.health:IsDead())
end

local function SetDebuffs(target, fx, numstacks)
    local speed    = TUNING.CAC_CHICKEN_EGG_GIANT_SLOW * numstacks
    local damage   = TUNING.CAC_CHICKEN_EGG_GIANT_DAMAGEMOD * numstacks
    local duration = TUNING.CAC_CHICKEN_EGG_GIANT_DURATION * numstacks

    if target.components.locomotor ~= nil then
        target.components.locomotor:AddSpeedModifier_Mult("cac_chickeneggbuff", speed)

        if TUNING.CAC_DEBUG_MODE then
            local target_speed_mod = target.components.locomotor:GetSpeedMultiplier()
            print("Cluck And Coop Mod - Chicken Egg Debuff Speed:", target_speed_mod)
        end
    end

    if target.components.combat ~= nil then
        target.components.combat:AddDamageModifier("cac_chickeneggbuff", damage)

        if TUNING.CAC_DEBUG_MODE then
            local target_damage_mod = target.components.combat:GetDamageModifier()
            print("Cluck And Coop Mod - Chicken Egg Debuff Damage:", target_damage_mod)
        end
    end

    fx:SetFXLevel(numstacks)
end

local function DoRefresh(target, data)
    table.remove(data.tasks, 1)

    if #data.tasks > 0 then
        SetDebuffs(target, data.fx, #data.tasks)
    else
        data.fx:KillFX()

        if target.components.locomotor ~= nil then
            target.components.locomotor:RemoveSpeedModifier_Mult("cac_chickeneggbuff")

            if TUNING.CAC_DEBUG_MODE then
                local target_speed_mod = target.components.locomotor:GetSpeedMultiplier()
                print("Cluck And Coop Mod - Chicken Egg Debuff Speed:", target_speed_mod)
            end
        end

        if target.components.combat ~= nil then
            target.components.combat:RemoveDamageModifier("cac_chickeneggbuff")

            if TUNING.CAC_DEBUG_MODE then
                local target_damage_mod = target.components.combat:GetDamageModifier()
                print("Cluck And Coop Mod - Chicken Egg Debuff Damage:", target_damage_mod)
            end
        end

        target._slow = nil
    end
end

local function ApplyDebuff(target, ismaintarget)
    if target == nil or not target:IsValid() then
        return
    end

    local data = target._slow
    local shouldrefresh

    if data == nil then
        data = { tasks = {}, fx = SpawnPrefab("cac_chicken_egg_slow_fx") }

        data.fx.entity:SetParent(target.entity)
        data.fx:StartFX(target, not ismaintarget and math.random() * 0.3 or nil)

        target._slow = data
        shouldrefresh = true
    elseif #data.tasks < TUNING.CAC_CHICKEN_EGG_GIANT_STACK then
        shouldrefresh = true
    else
        table.remove(data.tasks, 1):Cancel()
    end

    table.insert(data.tasks, target:DoTaskInTime(TUNING.CAC_CHICKEN_EGG_GIANT_DURATION, DoRefresh, data))

    if shouldrefresh then
        SetDebuffs(target, data.fx, #data.tasks)
    end
end

local function SpawnEggCrackEffects(inst)
    local x, y, z = inst.Transform:GetWorldPosition()

    local fx1 = SpawnPrefab("cac_chicken_egg_fx")
    fx1.Transform:SetPosition(x, y, z)
    fx1.SoundEmitter:PlaySound("cac_sounds/common/chickenegg/break") -- CUSTOM SOUND
    fx1.SoundEmitter:PlaySound("dontstarve/creatures/egg/egg_hatch_crack")

    local fx2 = SpawnPrefab("cac_chicken_egg_crack_fx")
    fx2.Transform:SetPosition(x, y, z)
end

local function OnThrown(inst, data)
    inst.AnimState:PlayAnimation("spin_loop", true)

    if inst._eggstyle == nil then
        inst._eggstyle = math.random(1, 5)
    end

    inst.AnimState:OverrideSymbol("egg1", "cac_chicken_eggs_large", "egg"..inst._eggstyle)
    inst.AnimState:PlayAnimation("spin_loop", true)
end

local function OnHit(inst, attacker, target)
    inst.AnimState:SetOrientation(ANIM_ORIENTATION.Default)
    inst.AnimState:PlayAnimation("idle")

    ApplyDebuff(target, true)
    SpawnEggCrackEffects(inst)

    inst:Remove()
end

-- Hatching Chickens 101 by Ms. Wickerbottom.
local function OnPutInInventory(inst)
    if inst.components.hatchableegg ~= nil then
        inst.components.hatchableegg:StopUpdating()
    end
end

local function OnDropped(inst)
    local x, _, z = inst.Transform:GetWorldPosition()

    if inst.components.hatchableegg ~= nil then
        if inst:GetIsOnWater(x, 0, z) then
            inst.components.hatchableegg:StopUpdating()
        else
            inst.components.hatchableegg:StartUpdating()
        end
    end
end

local function OnCrack(inst)
    inst.SoundEmitter:PlaySound("dontstarve/creatures/egg/egg_hatch_crack")
    inst:Remove()
end

local function OnHatch(inst)
    local fx = SpawnPrefab("cac_chicken_egg_fx")
    fx.Transform:SetPosition(inst.Transform:GetWorldPosition())

    local chicken = SpawnPrefab("cac_chicken")
    chicken.Transform:SetPosition(inst.Transform:GetWorldPosition())

    if chicken.components.sleeper ~= nil then
        chicken.components.sleeper:GoToSleep()
    end

    chicken.SoundEmitter:PlaySound("dontstarve/creatures/egg/egg_hatch_crack")

    inst:Remove()
end

local function OnCheckHatch(inst)
    if inst.components.inventoryitem ~= nil
    and inst.components.hatchableegg ~= nil
    and inst.components.playerprox ~= nil
    and inst.components.playerprox:IsPlayerClose() -- Can't use inst:IsAsleep(), check if someone is nearby instead.
    and not inst.components.inventoryitem:IsHeld() then
        local x, _, z = inst.Transform:GetWorldPosition()

        if not inst:GetIsOnWater(x, 0, z) and inst.components.hatchableegg.ready_to_hatch then
            OnHatch(inst)
        end
    end
end

local function OnEaten(inst, eater)
    if eater.components.talker ~= nil then
        eater.components.talker:Say(GetString(eater.prefab, "EAT_FOOD", "TALLBIRDEGG_CRACKED"))
    end
end

local function GetStatus(inst, viewer)
    local egg = inst.components.hatchableegg
    local timeleft = egg and egg:GetHatchTimeLeft()

    return timeleft and (timeleft <= 240 and "HATCHING"
    or timeleft >= 480 and "GENERIC")
    or nil
end

local function OnSave(inst, data)
    data.eggstyle = inst._eggstyle
end

local function OnLoad(inst, data)
    if data ~= nil and data.eggstyle then
        inst._eggstyle = data.eggstyle
    end

    inst:DoTaskInTime(0, RefreshEggs)
end

local function OnLoadLarge(inst, data)
    if data ~= nil and data.eggstyle then
        inst._eggstyle = data.eggstyle
    end

    inst:DoTaskInTime(0, RefreshLargeEggs)
end

local function OnLoadPostPass(inst)
    if inst.components.inventoryitem ~= nil and inst.components.inventoryitem:IsHeld() then
        OnPutInInventory(inst)
    end
end

local function chicken_eggfn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()

    MakeInventoryPhysics(inst)

    inst.AnimState:SetBank("cac_chicken_eggs")
    inst.AnimState:SetBuild("cac_chicken_eggs")

    inst:AddTag("meat")
    inst:AddTag("cookable")
    inst:AddTag("chicken_egg")

    inst._eggstyle = nil

    inst:AddComponent("bait")
    inst:AddComponent("inspectable")

    inst:AddComponent("modfloatable")
    inst.components.modfloatable:SetOnHitLandFn(OnHitLand)
    inst.components.modfloatable:SetOnHitWaterFn(OnHitWater)
    --inst.components.modfloatable.vert_offset = 0.2
    inst.components.modfloatable.size = "small"

    inst:AddComponent("inventoryitem")
    inst.components.inventoryitem.nosink = true

    inst:AddComponent("tradable")
    inst.components.tradable.goldvalue = 1

    inst:AddComponent("edible")
    inst.components.edible.healthvalue = TUNING.CAC_CHICKEN_EGG_HEALTH
    inst.components.edible.hungervalue = TUNING.CAC_CHICKEN_EGG_HUNGER
    inst.components.edible.sanityvalue = TUNING.CAC_CHICKEN_EGG_SANITY
    inst.components.edible.foodtype = "MEAT"
    inst.components.edible.ismeat = true

    inst:AddComponent("perishable")
    inst.components.perishable:SetPerishTime(TUNING.PERISH_FAST)
    inst.components.perishable:StartPerishing()
    inst.components.perishable.onperishreplacement = "rottenegg"

    inst:AddComponent("stackable")
    inst.components.stackable.maxsize = TUNING.STACK_SIZE_SMALLITEM

    inst:AddComponent("cookable")
    inst.components.cookable.product = "cac_chicken_egg_cooked"

    inst:DoTaskInTime(0, RefreshEggs)
    inst:ListenForEvent("stacksizechange", RefreshEggs)

    inst.OnSave = OnSave
    inst.OnLoad = OnLoad

    return inst
end

local function chicken_egg_giantfn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()

    inst.Transform:SetTwoFaced()

    MakeInventoryPhysics(inst)

    inst.AnimState:SetBank("cac_chicken_eggs_large")
    inst.AnimState:SetBuild("cac_chicken_eggs_large")

    inst:AddTag("meat")
    inst:AddTag("thrown")
    inst:AddTag("projectile")
    inst:AddTag("cookable")
    inst:AddTag("chicken_egg")

    inst._eggstyle = nil

    inst:AddComponent("bait")
    inst:AddComponent("inspectable")

    inst:AddComponent("modfloatable")
    inst.components.modfloatable:SetOnHitLandFn(OnHitLandLarge)
    inst.components.modfloatable:SetOnHitWaterFn(OnHitWaterLarge)
    inst.components.modfloatable.heavyitem = true
    inst.components.modfloatable.size = "small"

    inst:AddComponent("tradable")
    inst.components.tradable.goldvalue = 5

    inst:AddComponent("cookable")
    inst.components.cookable.product = "cac_chicken_egg_cooked"

    inst:AddComponent("edible")
    inst.components.edible.healthvalue = TUNING.CAC_CHICKEN_EGG_GIANT_HEALTH
    inst.components.edible.hungervalue = TUNING.CAC_CHICKEN_EGG_GIANT_HUNGER
    inst.components.edible.sanityvalue = TUNING.CAC_CHICKEN_EGG_GIANT_SANITY
    inst.components.edible.foodtype = "MEAT"
    inst.components.edible.ismeat = true

    inst:AddComponent("inventoryitem")
    inst.components.inventoryitem:SetOnPutInInventoryFn(OnPutInInventory)
    inst.components.inventoryitem:SetOnDroppedFn(OnDropped)
    inst.components.inventoryitem.nosink = true

    inst:AddComponent("weapon")
    inst.components.weapon.projectilelaunchsymbol = "swap_object"
    inst.components.weapon:SetDamage(TUNING.CAC_CHICKEN_EGG_GIANT_DAMAGE)
    inst.components.weapon:SetRange(8, 10)

    inst:AddComponent("projectile")
    inst.components.projectile:SetSpeed(TUNING.CAC_CHICKEN_EGG_GIANT_SPEED)
    inst.components.projectile:SetOnHitFn(OnHit)
    inst.components.projectile:SetHoming(true)

    inst:AddComponent("hatchableegg")
    inst.components.hatchableegg:SetHeatTypes(true, false)
    inst.components.hatchableegg:StartCrackMode("cac_chicken_egg_large_cracked", TUNING.CAC_CHICKEN_EGG_GIANT_CRACKTIME)
    inst.components.hatchableegg:SetOnCrackFn(OnCrack)

    inst:AddComponent("equippable")
    inst.components.equippable:SetOnEquip(OnEquip)
    inst.components.equippable:SetOnUnequip(OnUnequip)

    inst:DoTaskInTime(0, RefreshLargeEggs)

    inst.OnSave = OnSave
    inst.OnLoad = OnLoadLarge
    inst.OnLoadPostPass = OnLoadPostPass

    inst:ListenForEvent("onthrown", OnThrown)
    inst:ListenForEvent("ondropped", RefreshLargeEggs)
    inst:ListenForEvent("onputininventory", RefreshLargeEggs)

    return inst
end

local function chicken_egg_crackedfn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()

    inst.Transform:SetTwoFaced()

    MakeInventoryPhysics(inst)

    inst.AnimState:SetBank("cac_chicken_eggs_large")
    inst.AnimState:SetBuild("cac_chicken_eggs_large")
    inst.AnimState:PlayAnimation("idle_happy", true)
    inst.AnimState:OverrideSymbol("egg1", "cac_chicken_eggs_large", "egg_cracked")

    inst:AddTag("meat")
    inst:AddTag("cookable")
    inst:AddTag("chicken_egg")
    inst:AddTag("donotautopick")

    inst:AddComponent("modfloatable")
    inst.components.modfloatable:SetOnHitLandFn(OnHitLandCracked)
    inst.components.modfloatable:SetOnHitWaterFn(OnHitWaterCracked)
    inst.components.modfloatable.heavyitem = true
    inst.components.modfloatable.size = "small"

    inst:AddComponent("inspectable")
    inst.components.inspectable.getstatus = GetStatus

    inst:AddComponent("tradable")
    inst.components.tradable.goldvalue = 5

    inst:AddComponent("cookable")
    inst.components.cookable.product = "cac_chicken_egg_cooked"

    inst:AddComponent("edible")
    inst.components.edible:SetOnEatenFn(OnEaten)
    inst.components.edible.healthvalue = TUNING.CAC_CHICKEN_EGG_GIANT_HEALTH
    inst.components.edible.hungervalue = TUNING.CAC_CHICKEN_EGG_GIANT_HUNGER
    inst.components.edible.sanityvalue = TUNING.CAC_CHICKEN_EGG_GIANT_SANITY
    inst.components.edible.foodtype = "MEAT"
    inst.components.edible.ismeat = true

    inst:AddComponent("inventoryitem")
    inst.components.inventoryitem:SetOnPutInInventoryFn(OnPutInInventory)
    inst.components.inventoryitem:SetOnDroppedFn(OnDropped)
    inst.components.inventoryitem.nosink = true

    inst:AddComponent("playerprox")
    inst.components.playerprox:SetOnPlayerNear(OnCheckHatch)
    inst.components.playerprox:SetDist(8, 16)

    inst:AddComponent("hatchableegg")
    inst.components.hatchableegg:SetAllowedPhases(true, true, true)
    inst.components.hatchableegg:StartIncubateMode(TUNING.CAC_CHICKEN_EGG_GIANT_HATCHTIME)
    inst.components.hatchableegg:SetOnHatchFn(OnCheckHatch)

    inst.OnLoadPostPass = OnLoadPostPass

    return inst
end

local function chicken_egg_cookedfn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()

    MakeInventoryPhysics(inst)

    inst.AnimState:SetBank("cac_chicken_eggs")
    inst.AnimState:SetBuild("cac_chicken_eggs")
    inst.AnimState:PlayAnimation("cooked")

    inst:AddTag("meat")
    inst:AddTag("chicken_egg")

    inst:AddComponent("bait")
    inst:AddComponent("inspectable")

    inst:AddComponent("modfloatable")
    inst.components.modfloatable.size = "small"

    inst:AddComponent("inventoryitem")
    inst.components.inventoryitem.nosink = true

    inst:AddComponent("tradable")
    inst.components.tradable.goldvalue = 1

    inst:AddComponent("edible")
    inst.components.edible.healthvalue = TUNING.CAC_CHICKEN_EGG_COOKED_HEALTH
    inst.components.edible.hungervalue = TUNING.CAC_CHICKEN_EGG_COOKED_HUNGER
    inst.components.edible.sanityvalue = TUNING.CAC_CHICKEN_EGG_COOKED_SANITY
    inst.components.edible.foodtype = "MEAT"
    inst.components.edible.ismeat = true

    inst:AddComponent("perishable")
    inst.components.perishable:SetPerishTime(TUNING.PERISH_SLOW)
    inst.components.perishable:StartPerishing()
    inst.components.perishable.onperishreplacement = "rottenegg"

    inst:AddComponent("stackable")
    inst.components.stackable.maxsize = TUNING.STACK_SIZE_SMALLITEM

    return inst
end

return Prefab("cac_chicken_egg",        chicken_eggfn,         assets, prefabs),
Prefab("cac_chicken_egg_large",         chicken_egg_giantfn,   assets, prefabs),
Prefab("cac_chicken_egg_large_cracked", chicken_egg_crackedfn, assets, prefabs),
Prefab("cac_chicken_egg_cooked",        chicken_egg_cookedfn,  assets, prefabs)