require "TimedActions/ISBaseTimedAction"
require "HearingAid/HA_Core"

-- Fit the hearing aid: needs both arms broken, at least one of them an open fracture.
HAFitAction = ISBaseTimedAction:derive("HAFitAction")

function HAFitAction:isValid()
    local inv = self.character:getInventory()
    local has = isClient() and inv:containsID(self.item:getID()) or inv:contains(self.item)
    return has and HearingAid.fitProblem(self.character) == nil
end

function HAFitAction:start()
    self.item:setJobType(getText("ContextMenu_HA_Fit"))
    self.item:setJobDelta(0.0)
    self:setActionAnim("Loot")
end

function HAFitAction:update()
    self.item:setJobDelta(self:getJobDelta())
end

function HAFitAction:stop()
    self.item:setJobDelta(0.0)
    ISBaseTimedAction.stop(self)
end

function HAFitAction:perform()
    self.item:setJobDelta(0.0)
    ISBaseTimedAction.perform(self)
end

function HAFitAction:complete()
    local HA = HearingAid
    local problem = HA.fitProblem(self.character)
    if problem then
        HA.notify(self.character, problem, false)
        return true
    end
    local inv = self.character:getInventory()
    inv:Remove(self.item)
    sendRemoveItemFromContainer(inv, self.item)

    local aid = instanceItem(HA.ITEM)
    aid:getModData().HA_Charge = 1.0
    inv:AddItem(aid)
    sendAddItemToContainer(inv, aid)

    addXp(self.character, Perks.Doctor, 10)
    addXp(self.character, Perks.Electricity, 10)
    return true
end

function HAFitAction:getDuration()
    if self.character:isTimedActionInstant() then return 1 end
    return 400
end

function HAFitAction:new(character, item)
    local o = ISBaseTimedAction.new(self, character)
    o.item = item
    o.stopOnWalk = true
    o.stopOnRun = true
    o.maxTime = o:getDuration()   -- arm pain makes it slower (ISBaseTimedAction.adjustMaxTime)
    return o
end
