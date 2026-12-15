require "TimedActions/ISBaseTimedAction"
require "HearingAid/HA_Battery"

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
    local HA = HearingAid
    local aidMd = self.aid:getModData()
    local oldCharge = HA.getCharge(self.aid)
    local oldCap = aidMd.HA_BatCap
    local newCharge = self.battery:getCurrentUsesFloat()
    local newCap = self.battery:getModData().HA_Cap

    inv:Remove(self.battery)
    sendRemoveItemFromContainer(inv, self.battery)

    aidMd.HA_Charge = newCharge
    aidMd.HA_BatCap = newCap
    syncItemModData(self.character, self.aid)

    local old = instanceItem("Base.Battery")
    old:setUsedDelta(math.max(0, math.min(1, oldCharge)))
    if oldCap ~= nil then
        old:getModData().HA_Cap = oldCap
        HA.applyBatteryName(old)
    end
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
