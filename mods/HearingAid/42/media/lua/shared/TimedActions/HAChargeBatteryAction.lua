require "TimedActions/ISBaseTimedAction"
require "HearingAid/HA_Battery"

-- Charge a battery (or turn an improvised cell into a battery) at a battery charger
-- lying on `square`. source = "grid" (needs electricity, e.g. a generator) or "car" (car battery).
HAChargeBatteryAction = ISBaseTimedAction:derive("HAChargeBatteryAction")

function HAChargeBatteryAction:isValid()
    local inv = self.character:getInventory()
    local has = isClient() and inv:containsID(self.item:getID()) or inv:contains(self.item)
    if not has then return false end
    local dx = self.character:getX() - (self.square:getX() + 0.5)
    local dy = self.character:getY() - (self.square:getY() + 0.5)
    if dx * dx + dy * dy > 2.5 * 2.5 then return false end
    return HearingAid.chargeProblem(self.character, self.square, self.item, self.source) == nil
end

function HAChargeBatteryAction:waitToStart()
    self.character:faceLocation(self.square:getX(), self.square:getY())
    return self.character:shouldBeTurning()
end

function HAChargeBatteryAction:start()
    self.item:setJobType(getText("ContextMenu_HA_Charger"))
    self.item:setJobDelta(0.0)
    self:setActionAnim("Loot")
end

function HAChargeBatteryAction:update()
    self.item:setJobDelta(self:getJobDelta())
end

function HAChargeBatteryAction:stop()
    self.item:setJobDelta(0.0)
    ISBaseTimedAction.stop(self)
end

function HAChargeBatteryAction:perform()
    self.item:setJobDelta(0.0)
    ISBaseTimedAction.perform(self)
end

function HAChargeBatteryAction:complete()
    local HA = HearingAid
    local problem = HA.chargeProblem(self.character, self.square, self.item, self.source)
    if problem then
        HA.notify(self.character, problem, false)
        return true
    end
    local needed = HA.chargeNeeded(self.item)
    local inv = self.character:getInventory()

    if self.source == "car" then
        local car = HA.findCarBattery(self.character)
        car:setUsedDelta(math.max(0, car:getCurrentUsesFloat() - HA.carCost(needed)))
        syncItemFields(self.character, car)
    end

    if self.item:getFullType() == HA.CELL then
        -- the improvised cell becomes a battery with reduced capacity
        inv:Remove(self.item)
        sendRemoveItemFromContainer(inv, self.item)
        local battery = instanceItem("Base.Battery")
        battery:getModData().HA_Cap = HA.IMPROVISED_CAP
        battery:setUsedDelta(HA.IMPROVISED_CAP)
        HA.applyBatteryName(battery)
        inv:AddItem(battery)
        sendAddItemToContainer(inv, battery)
    else
        local newCap = math.max(0, HA.getCap(self.item) - HA.WEAR_PER_FULL * needed)
        self.item:getModData().HA_Cap = newCap
        self.item:setUsedDelta(newCap)
        HA.applyBatteryName(self.item)
        syncItemFields(self.character, self.item)
        syncItemModData(self.character, self.item)
    end
    HA.notify(self.character, "IGUI_HA_Charged", true)
    return true
end

function HAChargeBatteryAction:getDuration()
    if self.character:isTimedActionInstant() then return 1 end
    return math.max(50, HearingAid.chargeNeeded(self.item) * HearingAid.FULL_CHARGE_TIME)
end

function HAChargeBatteryAction:new(character, square, item, source)
    local o = ISBaseTimedAction.new(self, character)
    o.square = square
    o.item = item
    o.source = source
    o.stopOnWalk = true
    o.stopOnRun = true
    o.maxTime = o:getDuration()
    return o
end
