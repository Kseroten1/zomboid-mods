require "TimedActions/ISBaseTimedAction"
require "HearingAid/HA_Core"

-- Put a new battery into the hearing aid. The old one is given back (for chargers later).
HAReplaceBatteryAction = ISBaseTimedAction:derive("HAReplaceBatteryAction")

function HAReplaceBatteryAction:isValid()
    local inv = self.character:getInventory()
    if isClient() then
        return inv:containsID(self.aid:getID()) and inv:containsID(self.battery:getID())
    end
    return inv:contains(self.aid) and inv:contains(self.battery) and self.battery:getCurrentUsesFloat() > 0
end

function HAReplaceBatteryAction:perform()
    ISBaseTimedAction.perform(self)
end

function HAReplaceBatteryAction:complete()
    local inv = self.character:getInventory()
    local oldCharge = HearingAid.getCharge(self.aid)
    local newCharge = self.battery:getCurrentUsesFloat()

    inv:Remove(self.battery)
    sendRemoveItemFromContainer(inv, self.battery)

    self.aid:getModData().HA_Charge = newCharge
    syncItemModData(self.character, self.aid)

    local old = instanceItem("Base.Battery")
    old:setUsedDelta(math.max(0, math.min(1, oldCharge)))
    inv:AddItem(old)
    sendAddItemToContainer(inv, old)
    return true
end

function HAReplaceBatteryAction:getDuration()
    if self.character:isTimedActionInstant() then return 1 end
    return 60
end

function HAReplaceBatteryAction:new(character, aid, battery)
    local o = ISBaseTimedAction.new(self, character)
    o.aid = aid
    o.battery = battery
    o.stopOnWalk = false
    o.stopOnRun = true
    o.maxTime = o:getDuration()
    return o
end
