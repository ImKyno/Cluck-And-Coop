local _G            = GLOBAL
local require       = _G.require
local STRINGS       = _G.STRINGS
local ACTIONS       = _G.ACTIONS
local ActionHandler = _G.ActionHandler
local SpawnPrefab   = _G.SpawnPrefab

-- This action is meant for creatures not for players!
local EATFROM = _G.Action({ priority = 1 })
EATFROM.id    = "EATFROM" 
EATFROM.fn    = function(act)
    local doer = act.doer
    local target = act.target

    if doer == nil or target == nil or target:HasTag("burnt") then
        return false
    end

    if doer._has_food_buffered or doer._has_eaten_today then
        return false
    end

    local fueled = target.components.fueled

    if fueled == nil or fueled:GetPercent() <= 0 or fueled:IsEmpty() then
        return false
    end

    fueled:DoDelta(-TUNING.CAC_CHICKENTROUGH_CONSUME)

    target:DoTaskInTime(0, function()
        target:PushEvent("onfeed") -- Handles animations and other stuff.
    end)

    local food = SpawnPrefab("seeds")

    if food ~= nil and doer.components.inventory ~= nil then
        doer.components.inventory:GiveItem(food, nil, doer:GetPosition())
    end

    -- doer._has_food_buffered = true

    return true
end

AddAction(EATFROM)

ACTIONS.GIVE.stroverridefn = function(act)
    if act.target:HasTag("chicken2") then
        return STRINGS.ACTIONS.CAC_FEED
    end
end

ACTIONS.ADDFUEL.stroverridefn = function(act)
    if act.target:HasTag("chickentrough") then
        return STRINGS.ACTIONS.CAC_REFILL
    end
end