function onSay(player, words, param)
	if not StaffRoles.hasRole(player, StaffRoles.GOD) then
		return true
	end

	if param == "shutdown" then
		if not StaffRoles.hasRole(player, StaffRoles.GOD_OWNER) then
			player:sendCancelMessage("Only GOD Owner can shut down the server process.")
			return false
		end
		Game.setGameState(GAME_STATE_SHUTDOWN)
	else
		Game.setGameState(GAME_STATE_CLOSED)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Server is now closed.")
	end
	return false
end
