local _G            = GLOBAL
local require       = _G.require
local UpvalueHacker = require("tools/cac_upvaluehacker")
local PikoBrain     = require("brains/pikobrain")

local _PickupAction = UpvalueHacker.GetUpvalue(PikoBrain.OnStart, "PickupAction")

local function NewPickupAction(inst)
    local action = _PickupAction(inst)

    if action and action.target then
        if action.target:HasTag("chicken") then
            return nil
        end
    end

    return action
end

UpvalueHacker.SetUpvalue(PikoBrain.OnStart, NewPickupAction, "PickupAction")