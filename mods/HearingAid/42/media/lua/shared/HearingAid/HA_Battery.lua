-- Battery capacity, wear and charging helpers.
require "HearingAid/HA_Core"
local HA = HearingAid

HA.CHARGER          = "HearingAid.BatteryCharger"
HA.CELL             = "HearingAid.ImprovisedBatteryCell"
HA.WEAR_PER_FULL    = 0.10   -- capacity lost per full charge (partial charges count proportionally)
HA.DEAD_CAP         = 0.05   -- at or below this capacity a battery can no longer be charged
HA.IMPROVISED_CAP   = 0.60   -- capacity of a battery made from an improvised cell
HA.FULL_CHARGE_TIME = 1500   -- timed-action length of a full 0 -> 100% charge
HA.CAR_COST_PER_FULL = 0.05  -- car battery charge used per full battery charge
HA.CAR_BATTERIES    = { "Base.CarBattery1", "Base.CarBattery2", "Base.CarBattery3" }

function HA.isBattery(item)
    return item and item:getFullType() == "Base.Battery"
end

function HA.getCap(item)
    if item:getFullType() == HA.CELL then return HA.IMPROVISED_CAP end
    local c = item:getModData().HA_Cap
    if c == nil then return 1.0 end
    return c
end

function HA.isDead(item)
    return HA.isBattery(item) and HA.getCap(item) <= HA.DEAD_CAP
end

-- How much charge (0..1) charging would add.
function HA.chargeNeeded(item)
    if item:getFullType() == HA.CELL then return HA.IMPROVISED_CAP end
    if not HA.isBattery(item) or HA.isDead(item) then return 0 end
    return math.max(0, HA.getCap(item) - item:getCurrentUsesFloat())
end

function HA.canCharge(item)
    return HA.chargeNeeded(item) > 0.01
end

function HA.batteryName(item)
    local cap = HA.getCap(item)
    local pct = math.floor(cap * 100 + 0.5)
    if cap <= HA.DEAD_CAP then return getText("IGUI_HA_DeadBatteryName", pct) end
    return getText("IGUI_HA_BatteryName", pct)
end

-- Batteries that have been through a charger show their capacity in the name.
function HA.applyBatteryName(item)
    if HA.isBattery(item) and item:getModData().HA_Cap ~= nil then
        local name = HA.batteryName(item)
        if item:getName() ~= name then
            item:setName(name)
            item:setCustomName(true)
        end
    end
end

function HA.findChargerOn(square)
    if not square then return nil end
    local objs = square:getWorldObjects()
    for i = 0, objs:size() - 1 do
        local o = objs:get(i)
        local item = o:getItem()
        if item and item:getFullType() == HA.CHARGER then return o end
    end
    return nil
end

function HA.hasPower(square)
    return square ~= nil and square:haveElectricity()
end

function HA.findCarBattery(player)
    local best
    local inv = player:getInventory()
    for _, t in ipairs(HA.CAR_BATTERIES) do
        local list = inv:getAllTypeRecurse(t)
        for i = 0, list:size() - 1 do
            local b = list:get(i)
            if not best or b:getCurrentUsesFloat() > best:getCurrentUsesFloat() then best = b end
        end
    end
    return best
end

function HA.carCost(needed)
    return needed * HA.CAR_COST_PER_FULL
end

-- Returns nil if charging is possible, otherwise a translation key.
function HA.chargeProblem(player, square, item, source)
    if not HA.findChargerOn(square) then return "ContextMenu_HA_NoCharger" end
    if HA.isDead(item) then return "IGUI_HA_BatteryWornOut" end
    if not HA.canCharge(item) then return "ContextMenu_HA_NothingToCharge" end
    if source == "grid" then
        if not HA.hasPower(square) then return "ContextMenu_HA_NoPower" end
    else
        local car = HA.findCarBattery(player)
        if not car or car:getCurrentUsesFloat() < HA.carCost(HA.chargeNeeded(item)) then
            return "ContextMenu_HA_NoCarBattery"
        end
    end
    return nil
end

-- Keep battery names up to date on the client (names are not always synced).
if not isServer() then
    Events.EveryTenMinutes.Add(function()
        for i = 0, getNumActivePlayers() - 1 do
            local p = getSpecificPlayer(i)
            if p then
                local list = p:getInventory():getAllTypeRecurse("Base.Battery")
                for j = 0, list:size() - 1 do HA.applyBatteryName(list:get(j)) end
            end
        end
    end)
end
