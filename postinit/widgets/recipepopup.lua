local _G         = GLOBAL
local STRINGS    = _G.STRINGS
local RECIPETABS = _G.RECIPETABS

AddClassPostConstruct("widgets/recipepopup", function(self)
    local _Refresh = self.Refresh

    function self:Refresh()
        _Refresh(self)

        if not self.owner or not self.recipe then
            return
        end

        local builder = self.owner.components.builder

        if builder == nil then
            return
        end

        if builder.current_prototyper and builder.current_prototyper.components.prototyper
        and builder.current_prototyper:HasTag("mealgrinder")
        and self.recipe.tab == RECIPETABS.MEALING then
            if self.button and self.button.shown then
                self.button:SetText(STRINGS.UI.CRAFTING.MEALING)
            end

            if self.teaser and self.teaser.shown and _G.TheInput:ControllerAttached() then
                local controller_id = _G.TheInput:GetControllerID()

                self.teaser:SetString(
                    _G.TheInput:GetLocalizedControl(controller_id, CONTROL_ACCEPT)
                    .. " "
                    .. _G.STRINGS.UI.CRAFTING.MEALING
                )
            end
        end
    end
end)