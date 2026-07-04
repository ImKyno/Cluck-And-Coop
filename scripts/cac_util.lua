-- Some util functions because DS code is retarded and I don't want to write GetWorld() or GetClock() multiple times.
function IsCaveWorld()
    local world = GetWorld()
    return world ~= nil and world:HasTag("cave")
end

function IsIslandWorld()
    local world = GetWorld()
    return world ~= nil and world:HasTag("island")
end

function IsPorklandWorld()
    local world = GetWorld()
    return world ~= nil and world:HasTag("porkland")
end

local CLOCK_PHASES =
{
    day   = "IsDay",
    dusk  = "IsDusk",
    night = "IsNight",
}

function GetClockPhase(clockphase)
    local clock = GetClock()

    for _, phase in ipairs({clockphase}) do
        local fn = CLOCK_PHASES[phase]
        if fn and clock[fn](clock) then
            return true
        end
    end

    return false
end

local WORLD_SEASONS =
{
    -- Vanilla.
    autumn    = "IsAutumn",
    winter    = "IsWinter",

    -- Reign of Giants.
    spring    = "IsSpring",
    summer    = "IsSummer",

    -- Shipwrecked.
    mild      = "IsMildSeason",
    wet       = "IsWetSeason",
    green     = "IsGreenSeason",
    dry       = "IsDrySeason",

    -- Hamlet.
    temperate = "IsTemperateSeason",
    humid     = "IsHumidSeason",
    lush      = "IsLushSeason",
}

function GetWorldSeason(worldseason)
    local season = GetSeasonManager()

    for _, name in ipairs({worldseason}) do
        local fn = WORLD_SEASONS[name]
        if fn and season[fn](season) then
            return true
        end
    end

    return false
end

-- WOW, DS doesn't even have this function.
function LaunchAt(inst, launcher, target, speedmult, startheight, startradius, randomangleoffset)
    if inst ~= nil and inst.Physics ~= nil and inst.Physics:IsActive() and launcher ~= nil then
        local x, y, z = launcher.Transform:GetWorldPosition()
        local angleoffset = randomangleoffset or 30
        local angle

        if target ~= nil then
            local start_angle = 180 - angleoffset
            angle = (start_angle + (math.random() * angleoffset * 2) - target:GetAngleToPoint(x, 0, z)) * DEGREES
        else
            local down = TheCamera:GetDownVec()
            angle = math.atan2(down.z, down.x) + (math.random() * angleoffset * 2 - angleoffset) * DEGREES
        end

        local sina, cosa = math.sin(angle), math.cos(angle)
        local spd = (math.random() * 2 + 1) * (speedmult or 1)

        inst.Physics:Teleport(x + (startradius or 0) * cosa, startheight or .1, z + (startradius or 0) * sina)
        inst.Physics:SetVel(spd * cosa, math.random() * 2 + 4 + 2 * (speedmult or 1), spd * sina)
    end
end

-- Mom can I get shallowcopy? No, we already have shallowcopy at home.
-- shallowcopy at home:
function ShallowCopyTable(tbl)
    local copy = {}

    if tbl ~= nil then
        for k, v in pairs(tbl) do
            copy[k] = v
        end
    end

    return copy
end

function SpawnLootForPicker(prefab, amount, picker, pos, inst)
    for i = 1, amount do
        local loot = SpawnPrefab(prefab)

        if loot ~= nil then
            if picker ~= nil and picker.components.inventory ~= nil then
                picker.components.inventory:GiveItem(loot, nil, pos)
            else
                LaunchAt(loot, inst, nil, 1, 1)
            end
        end
    end
end

function DeployPlantableNormal(inst, pt)
    local tiletype = GetGroundTypeAtPosition(pt)
    local ground_OK = tiletype ~= GROUND.ROCKY and tiletype ~= GROUND.ROAD and tiletype ~= GROUND.IMPASSABLE
    and tiletype ~= GROUND.INTERIOR and tiletype ~= GROUND.UNDERROCK and tiletype ~= GROUND.WOODFLOOR
    and tiletype ~= GROUND.MAGMAFIELD and tiletype ~= GROUND.CARPET and tiletype ~= GROUND.CHECKER
    and tiletype ~= GROUND.ASH and tiletype ~= GROUND.VOLCANO and tiletype ~= GROUND.VOLCANO_ROCK
    and tiletype ~= GROUND.BRICK_GLOW and tiletype < GROUND.UNDERGROUND

    local ground = GetWorld()

    if ground.Map:IsWater(tiletype) then
        ground_OK = false
    end

    if ground_OK then
        local ents = TheSim:FindEntities(pt.x, pt.y, pt.z, 4, nil, { "player", "NOBLOCK", "FX" })
        local min_spacing = inst.components.deployable.min_spacing or 2

        for k, v in pairs(ents) do
            if v ~= inst and v:IsValid() and v.entity:IsVisible() and not v.components.placer and v.parent == nil then
                if distsq(Vector3(v.Transform:GetWorldPosition()), pt) < min_spacing * min_spacing then
                    return false
                end
            end
        end

        return true
    end

    return false
end

function DeployPlantableNoBeach(inst, pt)
    local tiletype = GetGroundTypeAtPosition(pt)
    local ground_OK = tiletype ~= GROUND.BEACH

    return ground_OK and DeployPlantableNormal(inst, pt)
end

function DeployPlantablePlantkin(inst, pt)
    if not GetPlayer():HasTag("plantkin") then
        return false
    end

    return DeployPlantableNormal(inst, pt)
end