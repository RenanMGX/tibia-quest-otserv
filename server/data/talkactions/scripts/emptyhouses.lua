function onSay(player, words, param)
	if not StaffRoles.hasRole(player, StaffRoles.GOD_OWNER) then
		return true
	end

	for _, house in ipairs(Game.getHouses()) do
		if house:getOwnerGuid() ~= 0 then
			house:setOwnerGuid(0)
			house:setAccessList(256, "")
			house:setAccessList(257, "")
			house:setAccessList(1, "")
		end
	end

	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "All houses have been emptied and items moved to depot.")
	return false
end
