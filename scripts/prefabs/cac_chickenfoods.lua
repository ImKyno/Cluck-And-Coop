local function MakePreparedFood(data)
    local assets =
    {
        Asset("ANIM", "anim/cac_cook_pot_food.zip"),
        Asset("ANIM", "anim/cac_cook_pot_food_yotp.zip"),

        Asset("IMAGE", "images/inventoryimages/cac_inventoryimages.tex"),
        Asset("ATLAS", "images/inventoryimages/cac_inventoryimages.xml"),
        Asset("ATLAS_BUILD", "images/inventoryimages/cac_inventoryimages.xml", 256),
    }

    local prefabs =
    {
        "spoiled_food",
    }

    local function OnSetFiesta(inst, active)
        if active then
            inst.AnimState:AddOverrideBuild("cac_cook_pot_food_yotp")

            if inst.components.inventoryitem ~= nil then
                inst.components.inventoryitem:ChangeImageName(data.name.."_yotp")
            end

            inst.buildoverride = "cac_cook_pot_food_yotp"
        else
            inst.AnimState:ClearOverrideBuild("cac_cook_pot_food_yotp")

            if inst.components.inventoryitem ~= nil then
                inst.components.inventoryitem:ChangeImageName(data.name)
            end

            inst.buildoverride = data.buildoverride
        end
    end

    local function fn()
        local inst = CreateEntity()

        inst.entity:AddTransform()
        inst.entity:AddAnimState()
        inst.entity:AddSoundEmitter()

        inst.Transform:SetScale(data.scale or 1, data.scale or 1, data.scale or 1)

        MakeInventoryPhysics(inst)

        inst.AnimState:SetBank("cac_cook_pot_food")
        inst.AnimState:SetBuild("cac_cook_pot_food")
        inst.AnimState:PlayAnimation(data.name, false)

        inst:AddTag("preparedfood")

        if data.fireproof ~= nil then
            inst:AddTag("fireprooffood")
        end

        if data.tags ~= nil then
            for k, v in pairs(data.tags) do
                inst:AddTag(v)
            end
        end

        inst.wet_prefix = data.wet_prefix
        inst.yotp_override = data.yotp or true
        inst.buildoverride = data.buildoverride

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

        inst:AddComponent("edible")
        inst.components.edible.healthvalue = data.health or 0
        inst.components.edible.hungervalue = data.hunger or 0
        inst.components.edible.sanityvalue = data.sanity or 0
        inst.components.edible.foodtype = data.foodtype or "GENERIC"
        inst.components.edible.foodstate = data.foodstate or "PREPARED"
        inst.components.edible.temperaturedelta = data.temperature or 0
        inst.components.edible.temperatureduration = data.temperatureduration or 0
        inst.components.edible.naughtyvalue = data.naughtiness or 0
        inst.components.edible.caffeinedelta = data.caffeinedelta or 0
        inst.components.edible.caffeineduration = data.caffeineduration or 0
        inst.components.edible.temperaturebump = data.temperaturebump or 0
        inst.components.edible.antihistamine = data.antihistamine or 0
        inst.components.edible:SetOnEatenFn(data.oneatenfn)

        if data.boost_surf ~= nil then
            inst.components.edible.surferdelta = TUNING.HYDRO_FOOD_BONUS_SURF
            inst.components.edible.surferduration = TUNING.FOOD_SPEED_MED
        end

        if data.boost_dry ~= nil then
            inst.components.edible.autodrydelta = TUNING.HYDRO_FOOD_BONUS_DRY
            inst.components.edible.autodryduration = TUNING.FOOD_SPEED_MED
        end

        if data.boost_cool ~= nil then
            inst.components.edible.autocooldelta = TUNING.HYDRO_PREPAREDFOOD_BONUS_COOL_RATE
        end

        if not data.fireproof ~= nil then
            MakeSmallBurnable(inst)
            MakeSmallPropagator(inst)
        end

        if inst.yotp_override ~= nil then
            inst:ListenForEvent("beginfiesta", function()
                OnSetFiesta(inst, true)
            end, GetWorld())

            inst:ListenForEvent("endfiesta", function()
                OnSetFiesta(inst, false)
            end, GetWorld())

            if GetAporkalypse() and GetAporkalypse():GetFiestaActive() then
                OnSetFiesta(inst, true)
            end
        end

        return inst
    end

    return Prefab(data.name, fn, assets, prefabs)
end

local prefs = {}
local foods = require("cac_preparedfoods")

for k, v in pairs(foods) do
    table.insert(prefs, MakePreparedFood(v))
end

return unpack(prefs)