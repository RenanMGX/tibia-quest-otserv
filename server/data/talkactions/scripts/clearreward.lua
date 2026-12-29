local CLEAR_REWARD_CD_STORAGE = 79120

function onSay(player, words, param)
	local now = os.time()
	local lastUse = player:getStorageValue(CLEAR_REWARD_CD_STORAGE)
	if lastUse > 0 and (now - lastUse) < 2 then
		player:sendCancelMessage("Aguarde um instante antes de limpar a Reward Chest novamente.")
		return false
	end
	player:setStorageValue(CLEAR_REWARD_CD_STORAGE, now)

	local removed = player:clearRewards()
	if removed <= 0 then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Sua Reward Chest já está vazia.")
		return false
	end

	player:sendTextMessage(MESSAGE_EVENT_ADVANCE,
		string.format("Reward Chest limpa com segurança: %d bolsa(s) removida(s).", removed))
	return false
end
