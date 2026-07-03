local _G            = GLOBAL
local require       = _G.require
local UpvalueHacker = require("tools/cac_upvaluehacker")
local ConsoleScreen = require("screens/consolescreen")

-- Gets rid of the annoying log when console closes.
local _Close = ConsoleScreen.Close
function ConsoleScreen:Close()
    if TUNING.CAC_DEBUG_MODE then
        _Close(self)
        _G.TheFrontEnd:HideConsoleLog()
    end
end

-- Adds our custom commands to the auto-complete.
local function AddConsoleCommands()
    local COMMAND_TESTS = UpvalueHacker.GetUpvalue(ConsoleScreen.SuggestCompletion, "COMMAND_TESTS")
    local CAC_COMMANDS  = { "cac_allchickenitems", "cac_allchickenfood" }

    for _, cmd in ipairs(CAC_COMMANDS) do
        if not table.contains(COMMAND_TESTS, cmd) then
            table.insert(COMMAND_TESTS, cmd)
        end
    end
end

AddClassPostConstruct("screens/consolescreen", AddConsoleCommands)