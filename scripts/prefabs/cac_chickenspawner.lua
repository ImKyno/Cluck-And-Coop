local assets = {}

local prefabs =
{
    "cac_chicken",
}

local function OnSpawn(inst, child)
    child.sg:GoToState("honk")

    -- Chickens spawned naturally will be possession of city pigs.
    if not child.components.scenariorunner then
        child:AddComponent("scenariorunner")
    end

    if child.components.scenariorunner ~= nil then
        child.components.scenariorunner:SetScript("set_city_possession_2")
        child.components.scenariorunner:Run()
    end
end

local function OnAddChildren(inst)
    if inst.components.childspawner.numchildrenoutside
    + inst.components.childspawner.childreninside >= inst.components.childspawner.maxchildren then
        inst.components.childspawner:StopSpawning()
    end
end

local function fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()

    inst:AddTag("NOBLOCK")
    inst:AddTag("CLASSIFIED")
    inst:AddTag("chickenspawner")

    inst:AddComponent("childspawner")
    inst.components.childspawner.childname = "cac_chicken"
    inst.components.childspawner.spawnoffscreen = true
    inst.components.childspawner:SetSpawnedFn(OnSpawn)
    inst.components.childspawner:SetSpawnPeriod(TUNING.CAC_CHICKEN_RELEASE_TIME)
    inst.components.childspawner:SetRegenPeriod(TUNING.CAC_CHICKEN_REGEN_TIME)
    inst.components.childspawner:SetMaxChildren(TUNING.CAC_CHICKEN_AMOUNT)
    inst.components.childspawner:StartSpawning()

    if not TUNING.CAC_CHICKEN_ENABLED then
        inst.components.childspawner.childreninside = 0
    end

    return inst
end

return Prefab("cac_chickenspawner", fn, assets, prefabs)