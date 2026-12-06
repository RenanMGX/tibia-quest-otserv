function onSay(player, words, param)
	if not ForgeSystem or not ForgeSystem.isEnabled() then
		player:sendCancelMessage("O sistema de Forge está temporariamente desativado pela administração.")
		return false
	end

	local action = string.trim(param or ""):lower()
	if action == "status" or action == "info" then
		local fatal = ForgeSystem.getPlayerFatalChance(player)
		local dodge = ForgeSystem.getPlayerDodgeChance(player)
		player:sendTextMessage(
			MESSAGE_STATUS_CONSOLE_BLUE,
			string.format("[Forge] Bônus ativos: Fatal (Onslaught): %.1f%% (+50%% dano) | Esquiva (Ruse): %.1f%%.", fatal, dodge)
		)
		return false
	end

	ForgeSystem.openWindow(player)
	return false
end
