function onSay(player, words, param)
	if not StaffRoles.hasRole(player, StaffRoles.GAMEMASTER) then
		return true
	end

	logCommand(player, words, param)

	local returnValue = Game.startRaid(param)
	if returnValue ~= RETURNVALUE_NOERROR then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, Game.getReturnMessage(returnValue))
	else
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Raid started.")
	end

	return false
end
