function onModalWindow(player, modalWindowId, buttonId, choiceId)
	if not DollsRewards or modalWindowId ~= DollsRewards.AD_MODAL_ID then
		return false
	end
	return DollsRewards.confirmAddon(player, buttonId, choiceId)
end
