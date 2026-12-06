function onPrepareDeath(player, killer)
	if LastManStanding and LastManStanding.players[player:getId()] then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "[Last Man Standing] Você foi eliminado do evento (sem perda de level, skills ou itens).")
		LastManStanding.leave(player, true)
		return false
	end
	return true
end

function onLogout(player)
	if LastManStanding and LastManStanding.players[player:getId()] then
		LastManStanding.leave(player, true)
	end
	return true
end
