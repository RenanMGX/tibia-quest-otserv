function onModalWindow(player, modalWindowId, buttonId, choiceId)
	if RewardConfirm then
		RewardConfirm.handleModal(player, modalWindowId, buttonId, choiceId)
	end
	return true
end

function onExtendedOpcode(player, opcode, buffer)
	if RewardConfirm and opcode == RewardConfirm.opcode then
		RewardConfirm.handleExtendedOpcode(player, opcode, buffer)
	end
	return true
end

function onLogout(player)
	if RewardConfirm then
		RewardConfirm.onLogout(player)
	end
	return true
end
