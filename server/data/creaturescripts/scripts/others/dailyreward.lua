function onModalWindow(player, modalWindowId, buttonId, choiceId)
	if not DailyReward or modalWindowId ~= DailyReward.config.modalId then
		return true
	end

	if buttonId == DailyReward.config.buttonClaim then
		local ok, msg = DailyReward.claim(player)
		if not ok then
			player:sendCancelMessage(msg)
		end
	end
	return true
end
