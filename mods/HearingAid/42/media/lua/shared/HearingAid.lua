-- Hearing Aid: while worn, removes Deaf / Hard of Hearing traits; restores them when taken off.
-- Runs for the local player (SP and MP clients). In MP the change is sent to the server with
-- SyncXp, the same way the game's admin Player Stats panel adds/removes traits.
local ITEM = "HearingAid.HearingAid"
local MANAGED = {
    { trait = CharacterTrait.DEAF,            key = "HearingAid_RemovedDeaf" },
    { trait = CharacterTrait.HARD_OF_HEARING, key = "HearingAid_RemovedHardOfHearing" },
}

local function isWearingAid(player)
    local worn = player:getWornItems()
    if not worn then return false end
    for i = 0, worn:size() - 1 do
        local item = worn:get(i):getItem()
        if item and item:getFullType() == ITEM then return true end
    end
    return false
end

local function updatePlayer(player)
    if not player or player:isDead() or not player:isLocalPlayer() then return end
    local md = player:getModData()
    local traits = player:getCharacterTraits()
    local wearing = isWearingAid(player)
    local changed = false
    for _, m in ipairs(MANAGED) do
        if wearing then
            if player:hasTrait(m.trait) then
                traits:remove(m.trait)
                md[m.key] = true
                changed = true
            end
        elseif md[m.key] then
            if not player:hasTrait(m.trait) then traits:add(m.trait) end
            md[m.key] = nil
            changed = true
        end
    end
    if changed and isClient() then
        SyncXp(player)
        player:transmitModData()
    end
end

local function updateAll()
    if isServer() then return end
    for i = 0, getNumActivePlayers() - 1 do updatePlayer(getSpecificPlayer(i)) end
end

Events.OnClothingUpdated.Add(function(character)
    if not isServer() and instanceof(character, "IsoPlayer") then updatePlayer(character) end
end)
Events.EveryOneMinute.Add(updateAll)
