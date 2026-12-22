-- Asura Mirror: espelho no Asura Palace (ActionID 45101) -> area separada (Level 250+)

function onUse(player, item, fromPosition, target, toPosition, isHotkey)
	if not HuntVaults then
		return false
	end

	if player:getLevel() < HuntVaults.MIN_LEVEL then
		player:sendTextMessage(MESSAGE_STATUS_SMALL, "Voce precisa ser level " .. HuntVaults.MIN_LEVEL .. " ou superior para atravessar o espelho.")
		fromPosition:sendMagicEffect(CONST_ME_POFF)
		return true
	end

	local dest = HuntVaults.ASURA_DEST
	if not Tile(dest) then
		player:sendTextMessage(MESSAGE_STATUS_SMALL, "O espelho esta turvo. Avise a equipe (destino indisponivel).")
		return true
	end

	player:teleportTo(dest)
	dest:sendMagicEffect(CONST_ME_TELEPORT)
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Voce atravessa o espelho e chega ao Asura Mirror.")
	return true
end
