if not TUNING.CAC_DEBUG_MODE then
    print("Cluck and Coop Mod - Debug Mode isn't enabled, disabling debug commands!")
    return
end

function c_cacallchickenitems()
    local player = GetPlayer()

    if player ~= nil then
        c_select(player)

        if player.components.inventory ~= nil then
            player.components.inventory:Equip(c_spawn("krampus_sack", nil, true))
        end

        c_give("cac_chicken",                   nil, true)
        c_give("cac_chicken_coop",              nil, true)
        c_give("cac_chicken_egg",                40, true)
        c_give("cac_chicken_egg_cooked",         40, true)
        c_give("cac_chicken_egg_large",          10, true)
        c_give("cac_chicken_egg_large_cracked", nil, true)
    end
end

function c_cacallchickenfood()
    local player = GetPlayer()

    if player ~= nil then
        c_select(player)

        if player.components.inventory ~= nil then
            player.components.inventory:Equip(c_spawn("krampus_sack", nil, true))
        end

        c_give("cac_chickenbreakfast",  40, true)
        c_give("cac_chickenburger",     40, true)
        c_give("cac_chickencroquet",    40, true)
        c_give("cac_chickeneggsoup",    40, true)
        c_give("cac_chickeneggstew",    40, true)
        c_give("cac_chickenmayonnaise", 40, true)
        c_give("cac_chickennuggets",    40, true)
        c_give("cac_chickenomelette",   40, true)
        c_give("cac_chickenrotisserie", 40, true)
        c_give("cac_chickentalleggs",   40, true)
        c_give("cac_chickenwings",      40, true)
        c_give("loafbread",             40, true)
    end
end

function c_cacallingredients()
    local player = GetPlayer()

    if player ~= nil then
        c_select(player)

        if player.components.inventory ~= nil then
            player.components.inventory:Equip(c_spawn("krampus_sack", nil, true))
        end

        c_give("cac_chicken",           nil, true)
        c_give("cac_chicken_coop",      nil, true)
        c_give("cac_chicken_egg",        40, true)
        c_give("cac_chicken_egg_cooked", 40, true)
        c_give("cac_chicken_egg_large", nil, true)
        c_give("flour",                  40, true)
        c_give("spotspice",              40, true)
        c_give("spotsprig",              40, true)
        c_give("pepper",                 40, true)
        c_give("pepper_cooked",          40, true)
        c_give("wheat",                  40, true)
        c_give("wheat_cooked",           40, true)
        c_give("loafbread",              40, true)
        c_give("foliage",                40, true)
        c_give("aloe",                   40, true)
        c_give("aloe_cooked",            40, true)
        c_give("drumstick",              20, true)
        c_give("drumstick_cooked",       20, true)
    end
end

function c_cacspawncookpots(warly)
    local player = GetPlayer()

    if player ~= nil then
        local x, y, z = player.Transform:GetWorldPosition()
        local n = 12
        local sector = 2 * math.pi / n

        for i = 1, n, 1 do
            local cookpot

            if warly then
                cookpot = SpawnPrefab("portablecookpot")
            else
                cookpot = SpawnPrefab("cookpot")
            end

            if cookpot then
                cookpot.Transform:SetPosition(x + 5 * math.cos(i * sector), y, z + 5 * math.sin(i * sector))
            end
        end
    end
end

function c_cacremovedebuffs()
    local player = GetPlayer()

    if player ~= nil then
        if player.components.debuffable ~= nil then
            player.components.debuffable:RemoveAllDebuffs()
            print("Cluck and Coop Mod - Removed All Debuffs from player:", player)
        end
    end
end