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