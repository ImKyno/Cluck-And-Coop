require("prefabutil")

local function MakePlantable(data)
    local assets =
    {
        Asset("ANIM", "anim/"..data.build..".zip"),

        Asset("IMAGE", "images/inventoryimages/cac_inventoryimages.tex"),
        Asset("ATLAS", "images/inventoryimages/cac_inventoryimages.xml"),
        Asset("ATLAS_BUILD", "images/inventoryimages/cac_inventoryimages.xml", 256),
    }

    local function OnDeploy(inst, pt, deployer)
        local plant = SpawnPrefab(data.name)

        if plant ~= nil then
            plant.Transform:SetPosition(pt:Get())

            if inst.components.stackable ~= nil then
                inst.components.stackable:Get():Remove()
            end

            if plant.components.pickable ~= nil then
                plant.components.pickable:OnTransplant()
            end

            if deployer ~= nil and deployer.SoundEmitter ~= nil then
                deployer.SoundEmitter:PlaySound("dontstarve/common/plant")
            end
        end
    end

    local function fn()
        local inst = CreateEntity()

        inst.entity:AddTransform()
        inst.entity:AddAnimState()
        inst.entity:AddSoundEmitter()

        inst.Transform:SetScale(data.scale or 1, data.scale or 1, data.scale or 1)

        MakeInventoryPhysics(inst)

        inst.AnimState:SetBank(data.bank)
        inst.AnimState:SetBuild(data.build)
        inst.AnimState:PlayAnimation("dropped")

        inst:AddTag("plant")
        inst:AddTag("deployedplant")

        if data.firerpoof ~= nil then
            inst:AddTag("firerpoof")
        end

        if data.tags ~= nil then
            for i, v in pairs(data.tags) do
                inst:AddTag(v)
            end
        end

        inst:AddComponent("modfloatable")
        inst.components.modfloatable.heavyitem = true

        inst:AddComponent("inventoryitem")
        inst.components.inventoryitem.nosink = true

        inst:AddComponent("inspectable")
        inst.components.inspectable.nameoverride = data.nameoverride or "dug_"..data.name

        inst:AddComponent("stackable")
        inst.components.stackable.maxsize = data.stacksize or TUNING.STACK_SIZE_LARGEITEM

        inst:AddComponent("appeasement")
        inst.components.appeasement.appeasementvalue = TUNING.WRATH_SMALL

        if data.fuel ~= nil then
            inst:AddComponent("fuel")
            inst.components.fuel.fuelvalue = TUNING.LARGE_FUEL
        end

        inst:AddComponent("edible")
        inst.components.edible.foodtype = "WOOD"
        inst.components.edible.woodiness = 10

        inst:AddComponent("deployable")
        inst.components.deployable.ondeploy = OnDeploy
        inst.components.deployable.test = data.testfn or DeployPlantableNormal
        inst.components.deployable.min_spacing = data.minspace or 2
        inst.components.deployable.product = data.name

        if not data.fireproof then
            MakeMediumBurnable(inst, TUNING.LARGE_BURNTIME)
            MakeSmallPropagator(inst)
            inst.components.burnable:MakeDragonflyBait(3)
        end

        return inst
    end

    return Prefab("dug_"..data.name, fn, assets)
end

local plantables =
{
    {
        name     = "spotbush",
        bank     = "cac_spotbush",
        build    = "cac_spotbush",
        tags     = { "spotbush" },
        testfn   = DeployPlantableNoBeach,
        fuel     = true,
    },

    {
        name     = "wheatplant",
        bank     = "cac_wheatplant",
        build    = "cac_wheatplant",
        tags     = { "wheatplant" },
        fuel     = true,
        minspace = 1,
    },
}

local prefabs = {}

for k, v in ipairs(plantables) do
    table.insert(prefabs, MakePlantable(v))
    table.insert(prefabs, MakePlacer("dug_"..v.name.."_placer", v.bank or v.name, v.build or v.name, v.anim or "idle"))
end

return unpack(prefabs)