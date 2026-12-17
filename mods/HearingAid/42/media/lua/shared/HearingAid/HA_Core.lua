-- Hearing Aid: shared helpers and the trait / battery logic.
HearingAid = HearingAid or {}
local HA = HearingAid

HA.ITEM          = "HearingAid.HearingAid"
HA.ITEM_UNFITTED = "HearingAid.HearingAidUnfitted"
HA.BATTERY_DAYS  = 3                                    -- one full battery lasts this many in-game days
HA.DRAIN_PER_MIN = 1 / (HA.BATTERY_DAYS * 24 * 60)
HA.OPEN_CHANCE   = 50                                   -- % chance that a broken arm is an open fracture

local ARM_PARTS = {
    L = { BodyPartType.Hand_L, BodyPartType.ForeArm_L, BodyPartType.UpperArm_L },
    R = { BodyPartType.Hand_R, BodyPartType.ForeArm_R, BodyPartType.UpperArm_R },
}
HA.FOREARM = { L = BodyPartType.ForeArm_L, R = BodyPartType.ForeArm_R }

-- ---------------------------------------------------------------- arms

function HA.isArmBroken(player, side)
    local bd = player:getBodyDamage()
    for _, t in ipairs(ARM_PARTS[side]) do
        if bd:getBodyPart(t):getFractureTime() > 0 then return true end
    end
    return false
end

function HA.brokenArmCount(player)
    return (HA.isArmBroken(player, "L") and 1 or 0) + (HA.isArmBroken(player, "R") and 1 or 0)
end

-- Open fracture: marked when an arm was broken with the mod (and stays until the bone heals),
-- or any fracture with a deep wound on the same body part (e.g. from a car crash).
function HA.isArmOpen(player, side)
    if not HA.isArmBroken(player, side) then return false end
    if player:getModData()["HA_Open_" .. side] then return true end
    local bd = player:getBodyDamage()
    for _, t in ipairs(ARM_PARTS[side]) do
        local part = bd:getBodyPart(t)
        if part:getFractureTime() > 0 and (part:isDeepWounded() or part:stitched()) then return true end
    end
    return false
end

-- Returns nil if the player can fit the hearing aid, otherwise a translation key with the reason.
function HA.fitProblem(player)
    if HA.brokenArmCount(player) < 2 then return "ContextMenu_HA_NeedBothBroken" end
    if not (HA.isArmOpen(player, "L") or HA.isArmOpen(player, "R")) then return "ContextMenu_HA_NeedOpen" end
    return nil
end

function HA.hasBluntWeapon(player)
    local w = player:getPrimaryHandItem()
    if not w or not instanceof(w, "HandWeapon") or w:isRanged() then return false end
    local s = w:getScriptItem()
    return s:containsWeaponCategory(WeaponCategory.BLUNT) or s:containsWeaponCategory(WeaponCategory.SMALL_BLUNT)
end

-- Returns nil if `attacker` may break `side` arm of `target`, otherwise a translation key.
-- Consent of another player is checked only where it is known (server / single player).
function HA.breakProblem(attacker, target, side)
    if not HA.hasBluntWeapon(attacker) then return "ContextMenu_HA_NeedBlunt" end
    if HA.isArmBroken(target, side) then return "ContextMenu_HA_AlreadyBroken" end
    if attacker == target then
        if HA.brokenArmCount(target) > 0 then return "ContextMenu_HA_SelfOnlyFirst" end
    else
        local dx, dy = attacker:getX() - target:getX(), attacker:getY() - target:getY()
        if dx * dx + dy * dy > 2.5 * 2.5 then return "ContextMenu_HA_TooFar" end
        if not isClient() and not target:getModData().HA_AllowArmBreak then return "IGUI_HA_NoConsent" end
    end
    return nil
end

-- ---------------------------------------------------------------- messages

function HA.notify(player, key, good)
    if isServer() then
        sendServerCommand(player, "HearingAid", "msg", { key = key, good = good and true or false })
    elseif HaloTextHelper and player:isLocalPlayer() then
        if good then HaloTextHelper.addGoodText(player, getText(key))
        else HaloTextHelper.addBadText(player, getText(key)) end
    end
end

-- ---------------------------------------------------------------- the aid

function HA.getWornAid(player)
    local worn = player:getWornItems()
    if not worn then return nil end
    for i = 0, worn:size() - 1 do
        local item = worn:get(i):getItem()
        if item and item:getFullType() == HA.ITEM then return item end
    end
    return nil
end

function HA.getCharge(aid)
    local c = aid:getModData().HA_Charge
    if c == nil then return 0 end -- unknown origin: treat as empty
    return c
end

-- Trait effect, applied for the local player (the client is the one that hears).
-- Active aid: Deaf -> Hard of Hearing, Hard of Hearing -> normal. Restored when inactive.
local function updateTraits(player)
    if not player or player:isDead() or not player:isLocalPlayer() then return end
    local md = player:getModData()
    local traits = player:getCharacterTraits()
    local aid = HA.getWornAid(player)
    local active = aid ~= nil and HA.getCharge(aid) > 0
    local changed = false

    if active then
        if player:hasTrait(CharacterTrait.DEAF) then
            traits:remove(CharacterTrait.DEAF)
            md.HA_RemovedDeaf = true
            if not player:hasTrait(CharacterTrait.HARD_OF_HEARING) then
                traits:add(CharacterTrait.HARD_OF_HEARING)
                md.HA_AddedHoH = true
            end
            changed = true
        end
        if player:hasTrait(CharacterTrait.HARD_OF_HEARING) and not md.HA_AddedHoH then
            traits:remove(CharacterTrait.HARD_OF_HEARING)
            md.HA_RemovedHoH = true
            changed = true
        end
    else
        if md.HA_AddedHoH then
            traits:remove(CharacterTrait.HARD_OF_HEARING)
            md.HA_AddedHoH = nil
            changed = true
        end
        if md.HA_RemovedDeaf then
            if not player:hasTrait(CharacterTrait.DEAF) then traits:add(CharacterTrait.DEAF) end
            md.HA_RemovedDeaf = nil
            changed = true
        end
        if md.HA_RemovedHoH then
            if not player:hasTrait(CharacterTrait.HARD_OF_HEARING) then traits:add(CharacterTrait.HARD_OF_HEARING) end
            md.HA_RemovedHoH = nil
            changed = true
        end
    end

    if changed and isClient() then
        SyncXp(player)
        player:transmitModData()
    end
end

-- Clear the open-fracture mark once that arm has healed.
local function clearHealedMarks(player)
    local md = player:getModData()
    for _, side in ipairs({ "L", "R" }) do
        if md["HA_Open_" .. side] and not HA.isArmBroken(player, side) then
            md["HA_Open_" .. side] = nil
        end
    end
end

-- Battery drain, authoritative on the server (MP) or the local game (SP).
local syncCounter = 0
local function drainBattery(player)
    local aid = HA.getWornAid(player)
    if not aid then return end
    local md = aid:getModData()
    local before = HA.getCharge(aid)
    if before <= 0 then return end
    local after = math.max(0, before - HA.DRAIN_PER_MIN)
    md.HA_Charge = after
    if after <= 0 then HA.notify(player, "IGUI_HA_BatteryDead", false) end
    if isServer() and (after <= 0 or syncCounter == 0) then syncItemModData(player, aid) end
end

local function forEachPlayer(fn)
    if isServer() then
        local list = getOnlinePlayers()
        for i = 0, list:size() - 1 do fn(list:get(i)) end
    else
        for i = 0, getNumActivePlayers() - 1 do
            local p = getSpecificPlayer(i)
            if p and not p:isDead() then fn(p) end
        end
    end
end

Events.EveryOneMinute.Add(function()
    syncCounter = (syncCounter + 1) % 30
    forEachPlayer(function(p)
        clearHealedMarks(p)
        if not isClient() then drainBattery(p) end
        if not isServer() then updateTraits(p) end
    end)
end)

Events.OnClothingUpdated.Add(function(character)
    if not isServer() and instanceof(character, "IsoPlayer") then updateTraits(character) end
end)
