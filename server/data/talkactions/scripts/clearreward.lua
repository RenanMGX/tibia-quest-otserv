function onSay(player, words, param)
	local removed = 0
	local rewardIds = player:getRewardList()
	for _, rewardId in ipairs(rewardIds) do
		player:removeReward(rewardId)
		removed = removed + 1
	end

	player:sendTextMessage(MESSAGE_EVENT_ADVANCE,
		string.format("Reward Chest limpa: %d bolsa(s) removida(s).", removed))
	return false
end
