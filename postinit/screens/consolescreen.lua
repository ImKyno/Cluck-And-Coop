local _G            = GLOBAL
local require       = _G.require
local ConsoleScreen = require("screens/consolescreen")

local _Close = ConsoleScreen.Close
function ConsoleScreen:Close()
    if TUNING.CAC_DEBUG_MODE then
        _Close(self)
        _G.TheFrontEnd:HideConsoleLog()
    end
end