require "TimedActions/ISBaseTimedAction"
require "HearingAid/HA_Core"

-- Break the forearm of `target` (yourself, or another player standing next to you).
HABreakArmAction = ISBaseTimedAction:derive("HABreakArmAction")

function HABreakArmAction:isValid()
    return self.target and not self.target:isDead()
        and HearingAid.breakProblem(self.character, self.target, self.side) == nil
end

function HABreakArmAction:waitToStart()
    if self.character == self.target then return false end
    self.character:faceThisObject(self.target)
    return self.character:shouldBeTurning()
end

function HABreakArmAction:update()
    if self.character ~= self.target then self.character:faceThisObject(self.target) end
end

function HABreakArmAction:start()
    self:setActionAnim("Loot")
end

function HABreakArmAction:perform()
    ISBaseTimedAction.perform(self)
end

function HABreakArmAction:complete()
    local HA = HearingAid
    local problem = HA.breakProblem(self.character, self.target, self.side)
    if problem then
        HA.notify(self.character, problem, false)
        return true
    end

    local part = self.target:getBodyDamage():getBodyPart(HA.FOREARM[self.side])
    part:setFractureTime(ZombRandFloat(50, 70))
    part:setAdditionalPain(part:getAdditionalPain() + 60)

    local open = ZombRand(100) < HA.OPEN_CHANCE
    if open then
        part:generateDeepWound()
        self.target:getModData()["HA_Open_" .. self.side] = true
        if isServer() then
            sendServerCommand(self.target, "HearingAid", "markOpen", { side = self.side })
        end
    end
    syncBodyPart(part, 0xFFFFFFFFFFF)

    local key = open and "IGUI_HA_OpenFracture" or "IGUI_HA_Fracture"
    HA.notify(self.target, key, false)
    if self.character ~= self.target then HA.notify(self.character, key, false) end
    return true
end

function HABreakArmAction:getDuration()
    if self.character:isTimedActionInstant() then return 1 end
    return 100
end

function HABreakArmAction:new(character, target, side)
    local o = ISBaseTimedAction.new(self, character)
    o.target = target
    o.side = side
    o.stopOnWalk = true
    o.stopOnRun = true
    o.maxTime = o:getDuration()
    return o
end
