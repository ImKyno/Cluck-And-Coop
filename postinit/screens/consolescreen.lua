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