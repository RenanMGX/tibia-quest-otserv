function onSay(player, words, param)
	if not PerfDiag then
		player:sendTextMessage(MESSAGE_STATUS_SMALL, "Diagnóstico de performance indisponível no momento.")
		return false
	end
	return PerfDiag.onPlayerTalk(player)
end
