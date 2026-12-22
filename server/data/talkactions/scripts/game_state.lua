local stateLabels = {
	[GAME_STATE_STARTUP] = "STARTUP",
	[GAME_STATE_INIT] = "INIT",
	[GAME_STATE_NORMAL] = "NORMAL (Aberto)",
	[GAME_STATE_CLOSED] = "CLOSED (Fechado)",
	[GAME_STATE_SHUTDOWN] = "SHUTDOWN",
	[GAME_STATE_CLOSING] = "CLOSING",
	[GAME_STATE_MAINTAIN] = "MAINTAIN"
}

function onSay(player, words, param)
	if not StaffRoles.hasRole(player, StaffRoles.COMMUNITY_MANAGER) then
		return true
	end

	local cleanParam = string.trim(param or "")
	if cleanParam == "" then
		player:sendTextMessage(MESSAGE_STATUS_CONSOLE_BLUE, "[GameState] Atual: " .. (stateLabels[Game.getGameState()] or "Desconhecido"))
		return false
	end

	local req = cleanParam:lower()
	if req == "normal" or req == "open" or req == "aberto" then
		if logCommand then
			logCommand(player, words, param)
		end
		Game.setGameState(GAME_STATE_NORMAL)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Estado do servidor alterado para NORMAL (Aberto).")
	elseif req == "closed" or req == "close" or req == "fechado" then
		if logCommand then
			logCommand(player, words, param)
		end
		Game.setGameState(GAME_STATE_CLOSED)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Estado do servidor alterado para CLOSED (Fechado para novas conexões).")
	else
		player:sendCancelMessage("Uso: /gamestate [normal | closed] (shutdown é exclusivo de GOD Owner em /closeserver shutdown).")
	end
	return false
end