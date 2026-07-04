local function MakeIngredient(data, isseeds)
    local assets =
    {
        Asset("ANIM", "anim/cac_cooking_ingredients.zip"),

        Asset("IMAGE", "images/inventoryimages/cac_inventoryimages.tex"),
        Asset("ATLAS", "images/inventoryimages/cac_inventoryimages.xml"),
        Asset("ATLAS_BUILD", "images/inventoryimages/cac_inventoryimages.xml", 256),
    }

    local prefabs =
    {
        "spoiled_food",
    }

    local function OnDeploy(inst, pt, deployer)
        local prefab = nil

        if inst.components.plantable ~= nil then
            if inst.components.plantable.product and type(inst.components.plantable.product) == "function" then
                prefab = inst.components.plantable.product(inst)
            else
                prefab = inst.components.plantable.product or inst.prefab
            end

            local plant1 = SpawnPrefab("plant_normal")

            if plant1.components.crop ~= nil then
                plant1.components.crop:StartGrowing(prefab, inst.components.plantable.growtime, plant1)
            end

            plant1.Transform:SetPosition(pt.x, 0, pt.z)

            inst:Remove()
        end
    end

    local function fn()
        local inst = CreateEntity()

        inst.entity:AddTransform()
        inst.entity:AddAnimState()
        inst.entity:AddSoundEmitter()

        inst.Transform:SetScale(data.scale or 1, data.scale or 1, data.scale or 1)

        MakeInventoryPhysics(inst)

        inst.AnimState:SetBank(data.bankbuild or "cac_cooking_ingredients")
        inst.AnimState:SetBuild(data.bankbuild or "cac_cooking_ingredients")
        inst.AnimState:PlayAnimation(data.anim, false)

        if data.fireproof ~= nil then
            inst:AddTag("fireproof")
        end

        if data.tags ~= nil then
            for k, v in pairs(data.tags) do
                inst:AddTag(v)
            end
        end

        inst:AddComponent("bait")
        inst:AddComponent("inspectable")

        inst:AddComponent("modfloatable")
        inst.components.modfloatable.size = data.floatsize or "small"

        inst:AddComponent("inventoryitem")
        inst.components.inventoryitem.nosink = true

        inst:AddComponent("tradable")
        if data.goldvalue ~= nil then
            inst.components.tradable.goldvalue = data.goldvalue
        end

        inst:AddComponent("stackable")
        inst.components.stackable.maxsize = data.stacksize or TUNING.STACK_SIZE_SMALLITEM

        if data.cookable ~= nil then
            inst:AddComponent("cookable")
            inst.components.cookable.product = data.cookable
        end

        if data.edible ~= nil then
            inst:AddComponent("edible")
            inst.components.edible.healthvalue = data.health or 0
            inst.components.edible.hungervalue = data.hunger or 0
            inst.components.edible.sanityvalue = data.sanity or 0
            inst.components.edible.foodtype = data.foodtype or "GENERIC"
            inst.components.edible.foodstate = data.foodstate or "RAW"
        end

        if data.perishtime ~= nil and data.perishtime > 0 then
            inst:AddComponent("perishable")
            inst.components.perishable:SetPerishTime(data.perishtime)
            inst.components.perishable:StartPerishing()

            if data.perishproduct ~= nil then
                inst.components.perishable.onperishreplacement = data.perishproduct
            else
                inst.components.perishable.onperishreplacement = "spoiled_food"
            end
        end

        if data.seeds ~= nil then
            inst:AddComponent("plantable")
            inst.components.plantable.growtime = TUNING.SEEDS_GROW_TIME
            inst.components.plantable.product = data.seedproduct

            inst:AddComponent("deployable")
            inst.components.deployable.userrequiredtags = { "plantkin" }
            inst.components.deployable.ondeploy = OnDeploy
            inst.components.deployable.test = DeployPlantablePlantkin
            inst.components.deployable.min_spacing = 2
            inst.components.deployable.onlydeploybyplantkin = true
        end

        if not data.fireproof then
            MakeSmallBurnable(inst)
            MakeSmallPropagator(inst)
        end

        MakeBlowInHurricane(inst, TUNING.WINDBLOWN_SCALE_MIN.LIGHT, TUNING.WINDBLOWN_SCALE_MAX.LIGHT)

        return inst
    end

    return Prefab(data.name, fn, assets, prefabs)
end

local ingredients =
{
    {
        name        = "flour",
        anim        = "flour",
        tags        = { "flour" },
    },

    {
        name        = "spotspice",
        anim        = "spotspice",
        tags        = { "spotspice" },
    },

    {
        name        = "spotsprig",
        anim        = "spotsprig",
        tags        = { "spotsprig", "chickenfood" },
        health      = TUNING.SPOTSPRIG_HEALTH,
        hunger      = TUNING.SPOTSPRIG_HUNGER,
        sanity      = TUNING.SPOTSPRIG_SANITY,
        foodtype    = "SEEDS",
        perishtime  = TUNING.PERISH_MED,
        edible      = true,
    },

    {
        name        = "pepper",
        anim        = "pepper",
        tags        = { "pepper", "veggie" },
        health      = TUNING.PEPPER_HEALTH,
        hunger      = TUNING.PEPPER_HUNGER,
        sanity      = TUNING.PEPPER_SANITY,
        foodtype    = "VEGGIE",
        perishtime  = TUNING.PERISH_SLOW,
        cookable    = "pepper_cooked",
        edible      = true,
    },

    {
        name        = "pepper_cooked",
        anim        = "pepper_cooked",
        tags        = { "pepper", "veggie" },
        health      = TUNING.PEPPER_COOKED_HEALTH,
        hunger      = TUNING.PEPPER_COOKED_HUNGER,
        sanity      = TUNING.PEPPER_COOKED_SANITY,
        foodtype    = "VEGGIE",
        foodstate   = "COOKED",
        perishtime  = TUNING.PERISH_SLOW,
        edible      = true,
    },

    {
        name        = "pepper_seeds",
        bankbuild   = "seeds",
        anim        = "idle",
        tags        = { "seeds", "plant" },
        health      = TUNING.HEALING_TINY / 2,
        hunger      = TUNING.CALORIES_TINY,
        sanity      = 0,
        foodtype    = "SEEDS",
        perishtime  = TUNING.PERISH_SUPERSLOW,
        cookable    = "seeds_cooked",
        seedproduct = "pepper",
        edible      = true,
        seeds       = true,
    },

    {
        name        = "wheat",
        anim        = "wheat",
        tags        = { "wheat", "chickenfood" },
        health      = TUNING.WHEAT_HEALTH,
        hunger      = TUNING.WHEAT_HUNGER,
        sanity      = TUNING.WHEAT_SANITY,
        foodtype    = "SEEDS",
        perishtime  = TUNING.PERISH_SUPERSLOW,
        cookable    = "wheat_cooked",
        edible      = true,
    },

    {
        name        = "wheat_cooked",
        anim        = "wheat_cooked",
        tags        = { "wheat", "chickenfood" },
        health      = TUNING.WHEAT_COOKED_HEALTH,
        hunger      = TUNING.WHEAT_COOKED_HUNGER,
        sanity      = TUNING.WHEAT_COOKED_SANITY,
        foodtype    = "SEEDS",
        foodstate   = "COOKED",
        perishtime  = TUNING.PERISH_SUPERSLOW,
        edible      = true,
    },
}

local prefabs = {}

for k, v in pairs(ingredients) do
    table.insert(prefabs, MakeIngredient(v))

    if v.seeds then
        table.insert(prefabs, MakePlacer(v.name.."_placer", "plant_normal", "plant_normal", "placer"))
    end
end

return unpack(prefabs)