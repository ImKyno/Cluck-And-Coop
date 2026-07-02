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

local function ShouldNotAggro(attacker, target)
    local targets_target = target.components.combat ~= nil and target.components.combat.target or nil

    return targets_target ~= nil and targets_target:IsValid()
    and targets_target ~= attacker and attacker ~= nil and attacker:IsValid()
    and (GetTime() - target.components.combat.lastwasattackedbytargettime) < 4
    and (targets_target.components.health ~= nil and not targets_target.components.health:IsDead())
end

local function SetDebuffs(target, fx, numstacks)
    local speed    = TUNING.CAC_CHICKEN_EGG_GIANT_SLOW ^ numstacks
    local damage   = TUNING.CAC_CHICKEN_EGG_GIANT_DAMAGEMOD ^ numstacks
    local duration = TUNING.CAC_CHICKEN_EGG_GIANT_DURATION ^ numstacks

    if target.components.locomotor ~= nil then
        target.components.locomotor:AddSpeedModifier_Mult("cac_chickeneggbuff", speed, duration)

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

local function DoExplode(inst, thrower, target, no_hit_tags, damage, ismaintarget)
    local bx, by, bz = inst.Transform:GetWorldPosition()

    -- Find anything nearby that we might want to interact with.
    local entities = TheSim:FindEntities(bx, by, bz, TUNING.CAC_CHICKEN_EGG_GIANT_ATTACK_AOE * 1.5, EGG_MUSTHAVE_TAGS, no_hit_tags)

    local hit_a_target = false

    for i, v in ipairs(entities) do
        if v:IsValid() and v.entity:IsVisible() and inst.components.combat:CanTarget(v) then
            hit_a_target = true

            if thrower ~= nil and v.components.combat.target == nil then
                v.components.combat:GetAttacked(thrower, damage, inst)
            else
                inst.components.combat:DoAttack(v)
            end

            if v.components.locomotor ~= nil then
                local data = v._slow
                local shouldrefresh

                if data == nil then
                    data = { tasks = {}, fx = SpawnPrefab("cac_chicken_egg_slow_fx") }
                    data.fx.entity:SetParent(v.entity)
                    data.fx:StartFX(v, not ismaintarget and math.random() * 0.3 or nil)

                    v._slow = data

                    shouldrefresh = true
                elseif #data.tasks < TUNING.CAC_CHICKEN_EGG_GIANT_STACK then
                    shouldrefresh = true
                else
                    table.remove(data.tasks, 1):Cancel()
                end

                table.insert(data.tasks, v:DoTaskInTime(TUNING.CAC_CHICKEN_EGG_GIANT_DURATION, DoRefresh, data))

                if shouldrefresh then
                    SetDebuffs(v, data.fx, #data.tasks)
                end

                if not (ismaintarget or ShouldNotAggro(attacker, v)) and v.components.combat
                and v.components.combat:CanBeAttacked() then
                    v:PushEvent("attacked", { attacker = attacker, damage = 0, weapon = inst })
                end
            end
        end
    end
end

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

local function SetThrownPhysics(inst)
    inst.Physics:SetMass(1)
    inst.Physics:SetFriction(0)
    inst.Physics:SetDamping(0)
    inst.Physics:SetCollisionGroup(COLLISION.CHARACTERS)
    inst.Physics:SetCollisionMask(COLLISION.GROUND, COLLISION.OBSTACLES, COLLISION.ITEMS)
    inst.Physics:SetCapsule(0.2, 0.2)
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

local function OnInventoryThrown(inst)
    inst:AddTag("NOCLICK")
    inst.persists = false

    inst.AnimState:PlayAnimation("spin_loop", true)

    if inst._eggstyle == nil then
        inst._eggstyle = math.random(1, 5)
    end

    inst.AnimState:OverrideSymbol("egg1", "cac_chicken_eggs_large", "egg"..inst._eggstyle)

    SetThrownPhysics(inst)
end

local function OnInventoryHit(inst, attacker, target)
    local x, y, z = inst.Transform:GetWorldPosition()

    if inst:GetIsOnWater(x, y, z) then
        SpawnPrefab("splash_water").Transform:SetPosition(x, y, z)
    end

    SpawnEggCrackEffects(inst)

    DoExplode(inst, attacker, target, NO_TAGS_PLAYER, TUNING.CAC_CHICKEN_EGG_GIANT_DAMAGE, true)

    inst:Remove()
end

local function ReticuleTargetFn()
    local ground = GetWorld().Map
    local pos = Vector3()

    -- Attack range is 8, leave room for error.
    -- Min range was chosen to not hit yourself. (2 is the hit range).
    for r = 6.5, 3.5, -.25 do
        pos.x, pos.y, pos.z = pos(GetPlayer().entity:LocalToWorldSpace(r, 0, 0))

        if ground:IsPassableAtPoint(pos:Get()) then
            return pos
        end
    end

    return pos
end

local function KeepTargetFn(inst)
    return false
end

local function OnThrown(inst)
    inst.AnimState:PlayAnimation("spin_loop", true)
end

local function OnHit(inst, attacker, target)
    local x, y, z = inst.Transform:GetWorldPosition()

    if not IsPointCloseToWaterOrImpassable(x, y, z) then
        SpawnPrefab("splash_water").Transform:SetPosition(x, y, z)
    end

    SpawnEggCrackEffects(inst)

    DoExplode(inst, attacker, target, NO_TAGS_CHICKENEGG, TUNING.CAC_CHICKEN_EGG_GIANT_DAMAGE, true)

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
    inst:AddTag("catfood")
    inst:AddTag("eggfood")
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
    inst:AddTag("cookable")
    inst:AddTag("catfood")
    inst:AddTag("chicken_egg")
    inst:AddTag("weapon")
    inst:AddTag("noattack")
    inst:AddTag("projectile")
    inst:AddTag("eggfood")
    inst:AddTag("complexprojectile")

    inst:AddComponent("reticule")
    inst.components.reticule.targetfn = ReticuleTargetFn
    inst.components.reticule.ease = true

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

    inst:AddComponent("complexprojectile")
    inst.components.complexprojectile:SetHorizontalSpeed(15)
    inst.components.complexprojectile:SetGravity(-35)
    inst.components.complexprojectile:SetLaunchOffset(Vector3(.25, 1, 0))
    inst.components.complexprojectile:SetOnLaunch(OnInventoryThrown)
    inst.components.complexprojectile:SetOnHit(OnInventoryHit)

    inst:AddComponent("weapon")
    inst.components.weapon:SetDamage(TUNING.CAC_CHICKEN_EGG_GIANT_DAMAGE)
    inst.components.weapon:SetRange(8, 10)

    inst:AddComponent("combat")
    inst.components.combat:SetDefaultDamage(TUNING.CAC_CHICKEN_EGG_GIANT_DAMAGE)
    inst.components.combat:SetRange(TUNING.CAC_CHICKEN_EGG_GIANT_ATTACK_AOE)
    inst.components.combat:SetKeepTargetFunction(KeepTargetFn)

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
    inst:AddTag("catfood")
    inst:AddTag("eggfood")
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
    inst:AddTag("eggfood")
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

local function projectilefn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddPhysics()

    inst.Physics:SetDontRemoveOnSleep(true)

    inst.AnimState:SetBank("cac_chicken_eggs_large")
    inst.AnimState:SetBuild("cac_chicken_eggs_large")
    inst.AnimState:PlayAnimation("idle")

    inst:AddTag("NOCLICK")
    inst:AddTag("notarget")
    inst:AddTag("noattack")
    inst:AddTag("projectile")
    inst:AddTag("complexprojectile")

    inst:SetPrefabNameOverride("CAC_CHICKEN_EGG_LARGE")

    inst.persists = false
    inst._eggstyle = nil

    inst:AddComponent("complexprojectile")
    inst.components.complexprojectile:SetHorizontalSpeed(25)
    inst.components.complexprojectile:SetGravity(-90)
    inst.components.complexprojectile:SetLaunchOffset(PROJECTILE_LAUNCH_OFFSET)
    inst.components.complexprojectile:SetOnLaunch(OnThrown)
    inst.components.complexprojectile:SetOnHit(OnHit)

    inst:AddComponent("combat")
    inst.components.combat:SetDefaultDamage(TUNING.CAC_CHICKEN_EGG_GIANT_DAMAGE)
    inst.components.combat:SetRange(TUNING.CAC_CHICKEN_EGG_GIANT_ATTACK_AOE)
    inst.components.combat:SetKeepTargetFunction(KeepTargetFn)

    return inst
end

return Prefab("cac_chicken_egg",           chicken_eggfn,         assets,            prefabs),
Prefab("cac_chicken_egg_large",            chicken_egg_giantfn,   assets,            prefabs),
Prefab("cac_chicken_egg_large_cracked",    chicken_egg_crackedfn, assets,            prefabs),
Prefab("cac_chicken_egg_cooked",           chicken_egg_cookedfn,  assets,            prefabs),
Prefab("cac_chicken_egg_large_projectile", projectilefn,          projectile_assets, projectile_prefabs)