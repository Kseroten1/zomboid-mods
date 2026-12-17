-- Hearing Aid: very rare find on dead zombies, always with an empty battery.
-- Runs where loot is generated (server in MP, the game itself in SP).

local CHANCE = 2137 -- 1 in CHANCE corpses

local function onFillContainer(roomName, containerType, container)
    if containerType ~= "inventorymale" and containerType ~= "inventoryfemale" then return end
    if ZombRand(CHANCE) ~= 0 then return end
    local item = container:AddItem("HearingAid.HearingAid")
    if item then
        item:getModData().HA_Charge = 0
    end
end

Events.OnFillContainer.Add(onFillContainer)
