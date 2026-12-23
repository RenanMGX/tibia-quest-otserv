local wLabels = {
	[WORLD_TYPE_NO_PVP] = "No-PvP",
	[WORLD_TYPE_PVP] = "Open PvP",
	[WORLD_TYPE_PVP_ENFORCED] = "PvP-Enforced"
}

local sLabels = {
	[GAME_STATE_NORMAL] = "Normal",
	[GAME_STATE_CLOSED] = "Fechado",
	[GAME_STATE_MAINTAIN] = "Manutenção"
}

function onSay(player, words, param)
	if not StaffRoles.hasRole(player, StaffRoles.COMMUNITY_MANAGER) then
		return true
	end

	if logCommand then
		logCommand(player, words, param)
	end

	local uptime = getWorldUpTime()
	local h = math.floor(uptime / 3600)
	local m = math.floor((uptime % 3600) / 60)
	player:sendTextMessage(
		MESSAGE_STATUS_CONSOLE_BLUE,
		string.format(
			"[ServerStats] Players: %d | Monstros: %d | NPCs: %d | Estado: %s | WorldType: %s | Uptime: %dh %dm",
			Game.getPlayerCount(),
			Game.getMonsterCount(),
			Game.getNpcCount(),
			sLabels[Game.getGameState()] or tostring(Game.getGameState()),
			wLabels[Game.getWorldType()] or tostring(Game.getWorldType()),
			h, m
		)
	)
	return false
end