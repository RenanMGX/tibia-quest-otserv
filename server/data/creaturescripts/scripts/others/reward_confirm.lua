function onModalWindow(player, modalWindowId, buttonId, choiceId)
	if RewardConfirm then
		RewardConfirm.handleModal(player, modalWindowId, buttonId, choiceId)
	end
	return true
end
