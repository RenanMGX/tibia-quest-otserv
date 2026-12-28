function onExtendedOpcode(player, opcode, buffer)
	if LeverConfirm and opcode == LeverConfirm.opcode then
		return LeverConfirm.handleExtendedOpcode(player, opcode, buffer)
	end
	return false
end

function onModalWindow(player, modalWindowId, buttonId, choiceId)
	if LeverConfirm then
		return LeverConfirm.onModalWindow(player, modalWindowId, buttonId, choiceId)
	end
	return false
end

function onLogout(player)
	if LeverConfirm then
		return LeverConfirm.onLogout(player)
	end
	return true
end
