function onSay(player, words, param)
	if not RewardConfirm then
		player:sendCancelMessage("Sistema de confirmacao indisponivel.")
		return false
	end
	RewardConfirm.confirmByCode(player, param)
	return false
end
