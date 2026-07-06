local _G            = GLOBAL
local require       = _G.require
local ConsoleScreen = require("screens/consolescreen")

-- Gets rid of the annoying log when console closes.
local _Close = ConsoleScreen.Close
function ConsoleScreen:Close()
    _Close(self)

    if TUNING.CAC_DEBUG_MODE then
        _G.TheFrontEnd:HideConsoleLog()
    end
end