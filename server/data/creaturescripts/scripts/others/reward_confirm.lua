function onModalWindow(player, modalWindowId, buttonId, choiceId)
	if RewardConfirm and RewardConfirm.handleModal(player, modalWindowId, buttonId, choiceId) then
		return true
	end
	return false
end
