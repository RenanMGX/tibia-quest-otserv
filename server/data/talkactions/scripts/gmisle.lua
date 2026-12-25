function onSay(player, words, param)
	if not player:getGroup():getAccess() then
		return true
	end

	local destination = Position(34351, 31315, 7)
	local origin = player:getPosition()

	if not player:teleportTo(destination) then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Nao foi possivel teleportar para a Ilha dos GMs.")
		return false
	end

	origin:sendMagicEffect(CONST_ME_TELEPORT)
	destination:sendMagicEffect(CONST_ME_TELEPORT)
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Teleporte realizado para a Ilha dos GMs.")
	return false
end
