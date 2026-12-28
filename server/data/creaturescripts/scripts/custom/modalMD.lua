function onModalWindow(player, modalWindowId, buttonId, choiceId)
	if not DollsRewards or modalWindowId ~= DollsRewards.MD_MODAL_ID then
		return false
	end
	return DollsRewards.confirmMount(player, buttonId, choiceId)
end
