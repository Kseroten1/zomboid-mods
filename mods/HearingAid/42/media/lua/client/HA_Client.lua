require "HearingAid/HA_Core"
require "TimedActions/HABreakArmAction"
require "TimedActions/HAFitAction"
require "TimedActions/HAReplaceBatteryAction"
require "HearingAid/HA_Battery"
require "TimedActions/HAChargeBatteryAction"

local HA = HearingAid

-- ---------------------------------------------------------------- server messages

Events.OnServerCommand.Add(function(module, command, args)
    if module ~= "HearingAid" then return end
    local player = getPlayer()
    if not player then return end
    if command == "markOpen" and args and args.side then
        player:getModData()["HA_Open_" .. args.side] = true
    elseif command == "msg" and args and args.key then
        if args.good then HaloTextHelper.addGoodText(player, getText(args.key))
        else HaloTextHelper.addBadText(player, getText(args.key)) end
    end
end)

-- ---------------------------------------------------------------- helpers

local function addTooltip(option, key)
    option.notAvailable = true
    local tip = ISWorldObjectContextMenu.addToolTip()
    tip.description = getText(key)
    option.toolTip = tip
end

local function onBreak(playerObj, target, side)
    if target ~= playerObj then
        if not luautils.walkAdj(playerObj, target:getCurrentSquare(), true) then return end
    end
    ISTimedActionQueue.add(HABreakArmAction:new(playerObj, target, side))
end

local function addBreakMenu(context, playerObj, target, label)
    local option = context:addOption(label, nil, nil)
    local sub = ISContextMenu:getNew(context)
    context:addSubMenu(option, sub)
    for _, side in ipairs({ "L", "R" }) do
        local key = side == "L" and "ContextMenu_HA_LeftArm" or "ContextMenu_HA_RightArm"
        local o = sub:addOption(getText(key), playerObj, onBreak, target, side)
        local problem
        if playerObj == target then
            problem = HA.breakProblem(playerObj, target, side)
        else
            -- distance and consent are checked later: the player walks over first,
            -- and only the server knows whether the other player agreed
            problem = (not HA.hasBluntWeapon(playerObj) and "ContextMenu_HA_NeedBlunt")
                or (HA.isArmBroken(target, side) and "ContextMenu_HA_AlreadyBroken") or nil
        end
        if problem then addTooltip(o, problem) end
    end
end

local function findOtherPlayers(playerObj, worldobjects)
    local found, seen = {}, {}
    for _, obj in ipairs(worldobjects) do
        local sq = obj:getSquare()
        if sq then
            for dx = -1, 1 do
                for dy = -1, 1 do
                    local s = getCell():getGridSquare(sq:getX() + dx, sq:getY() + dy, sq:getZ())
                    if s then
                        local movers = s:getMovingObjects()
                        for i = 0, movers:size() - 1 do
                            local m = movers:get(i)
                            if instanceof(m, "IsoPlayer") and m ~= playerObj and not m:isDead() and not seen[m] then
                                seen[m] = true
                                table.insert(found, m)
                            end
                        end
                    end
                end
            end
        end
    end
    return found
end

local function setConsent(playerObj, value)
    playerObj:getModData().HA_AllowArmBreak = value or nil
    if isClient() then
        sendClientCommand(playerObj, "HearingAid", "setConsent", { value = value })
    end
end

-- ---------------------------------------------------------------- battery charger

local function findChargerSquare(worldobjects)
    for _, obj in ipairs(worldobjects) do
        local sq = obj:getSquare()
        if sq and HA.findChargerOn(sq) then return sq end
    end
    return nil
end

local function chargeableItems(playerObj)
    local result = {}
    local inv = playerObj:getInventory()
    for _, t in ipairs({ "Base.Battery", HA.CELL }) do
        local list = inv:getAllTypeRecurse(t)
        for i = 0, list:size() - 1 do
            local it = list:get(i)
            if HA.canCharge(it) and #result < 10 then table.insert(result, it) end
        end
    end
    return result
end

local function onCharge(playerObj, square, item, source)
    ISInventoryPaneContextMenu.transferIfNeeded(playerObj, item)
    if source == "car" then
        local car = HA.findCarBattery(playerObj)
        if car then ISInventoryPaneContextMenu.transferIfNeeded(playerObj, car) end
    end
    if luautils.walkAdj(playerObj, square, true) then
        ISTimedActionQueue.add(HAChargeBatteryAction:new(playerObj, square, item, source))
    end
end

local function itemLabel(item)
    local charge = math.floor(item:getCurrentUsesFloat() * 100 + 0.5)
    local cap = math.floor(HA.getCap(item) * 100 + 0.5)
    return getText("ContextMenu_HA_BatteryEntry", item:getDisplayName(), charge, cap)
end

local function addChargerMenu(context, playerObj, square)
    local root = context:addOption(getText("ContextMenu_HA_Charger"), nil, nil)
    local menu = ISContextMenu:getNew(context)
    context:addSubMenu(root, menu)
    local items = chargeableItems(playerObj)

    for _, source in ipairs({ "grid", "car" }) do
        local key = source == "grid" and "ContextMenu_HA_ChargeGrid" or "ContextMenu_HA_ChargeCar"
        local option = menu:addOption(getText(key), nil, nil)
        if #items == 0 then
            addTooltip(option, "ContextMenu_HA_NothingToCharge")
        elseif source == "grid" and not HA.hasPower(square) then
            addTooltip(option, "ContextMenu_HA_NoPower")
        elseif source == "car" and not HA.findCarBattery(playerObj) then
            addTooltip(option, "ContextMenu_HA_NoCarBattery")
        else
            local sub = ISContextMenu:getNew(menu)
            menu:addSubMenu(option, sub)
            for _, it in ipairs(items) do
                local o = sub:addOption(itemLabel(it), playerObj, onCharge, square, it, source)
                local problem = HA.chargeProblem(playerObj, square, it, source)
                if problem then addTooltip(o, problem) end
            end
        end
    end
end

-- ---------------------------------------------------------------- world menu

Events.OnFillWorldObjectContextMenu.Add(function(playerNum, context, worldobjects, test)
    if test then return end
    local playerObj = getSpecificPlayer(playerNum)
    if not playerObj or playerObj:isDead() or playerObj:getVehicle() then return end

    addBreakMenu(context, playerObj, playerObj, getText("ContextMenu_HA_BreakOwnArm"))
    for _, other in ipairs(findOtherPlayers(playerObj, worldobjects)) do
        local name = other:getDisplayName() or other:getUsername() or "?"
        addBreakMenu(context, playerObj, other, getText("ContextMenu_HA_BreakArmOf", name))
    end

    local chargerSquare = findChargerSquare(worldobjects)
    if chargerSquare then addChargerMenu(context, playerObj, chargerSquare) end

    local allowed = playerObj:getModData().HA_AllowArmBreak
    context:addOption(getText(allowed and "ContextMenu_HA_ConsentOff" or "ContextMenu_HA_ConsentOn"),
        playerObj, setConsent, not allowed)
end)

-- ---------------------------------------------------------------- inventory menu

local function findBattery(playerObj)
    local best
    local list = playerObj:getInventory():getAllTypeRecurse("Base.Battery")
    for i = 0, list:size() - 1 do
        local b = list:get(i)
        if b:getCurrentUsesFloat() > 0 and (not best or b:getCurrentUsesFloat() > best:getCurrentUsesFloat()) then
            best = b
        end
    end
    return best
end

local function onFit(playerObj, item)
    ISInventoryPaneContextMenu.transferIfNeeded(playerObj, item)
    ISTimedActionQueue.add(HAFitAction:new(playerObj, item))
end

local function onReplaceBattery(playerObj, aid, battery)
    ISInventoryPaneContextMenu.transferIfNeeded(playerObj, aid)
    ISInventoryPaneContextMenu.transferIfNeeded(playerObj, battery)
    ISTimedActionQueue.add(HAReplaceBatteryAction:new(playerObj, aid, battery))
end

Events.OnFillInventoryObjectContextMenu.Add(function(playerNum, context, items)
    local playerObj = getSpecificPlayer(playerNum)
    if not playerObj then return end
    for _, v in ipairs(items) do
        local item = v
        if type(v) == "table" and v.items then item = v.items[1] end
        if item and instanceof(item, "InventoryItem") then
            if item:getFullType() == HA.ITEM_UNFITTED then
                local o = context:addOption(getText("ContextMenu_HA_Fit"), playerObj, onFit, item)
                local problem = HA.fitProblem(playerObj)
                if problem then addTooltip(o, problem) end
                return
            elseif item:getFullType() == HA.ITEM then
                local pct = math.floor(HA.getCharge(item) * 100 + 0.5)
                local battery = findBattery(playerObj)
                local o = context:addOption(getText("ContextMenu_HA_ReplaceBattery", pct), playerObj, onReplaceBattery, item, battery)
                if not battery then addTooltip(o, "ContextMenu_HA_NoBattery") end
                return
            end
        end
    end
end)
