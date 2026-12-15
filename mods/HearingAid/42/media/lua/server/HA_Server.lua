require "HearingAid/HA_Core"

-- Consent to having your arms broken by other players is kept on the server.
Events.OnClientCommand.Add(function(module, command, player, args)
    if module ~= "HearingAid" then return end
    if command == "setConsent" then
        player:getModData().HA_AllowArmBreak = args and args.value and true or nil
    end
end)
