local GHOST_MODE_STORAGE = 79098

function onSay(player, words, param)
	if not StaffRoles.hasRole(player, StaffRoles.GAMEMASTER) then
		return true
	end

	local position = player:getPosition()
	local isGhost = not player:isInGhostMode()

	player:setGhostMode(isGhost)
	player:setStorageValue(GHOST_MODE_STORAGE, isGhost and 1 or 0)
	if isGhost then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Modo invisível ativado.")
	else
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Modo invisível desativado.")
		position.x = position.x + 1
	end
	return false
end
