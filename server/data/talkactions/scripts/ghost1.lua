local GHOST_MODE_STORAGE = 79098

function onSay(player, words, param)
	if not (StaffRoles and StaffRoles.hasRole(player, StaffRoles.GAMEMASTER)) and not player:getGroup():getAccess() then
		return true
	end

	local isGhost = not player:isInGhostMode()
	player:setGhostMode(isGhost)
	player:setStorageValue(GHOST_MODE_STORAGE, isGhost and 1 or 0)
	if isGhost then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Modo invisível ativado.")
	else
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Modo invisível desativado.")
	end
	return false
end
