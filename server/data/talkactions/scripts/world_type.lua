local labels = {
	[WORLD_TYPE_NO_PVP] = "no-pvp",
	[WORLD_TYPE_PVP] = "pvp",
	[WORLD_TYPE_PVP_ENFORCED] = "pvp-enforced"
}

local wMap = {
	nopvp = WORLD_TYPE_NO_PVP,
	["no-pvp"] = WORLD_TYPE_NO_PVP,
	optional = WORLD_TYPE_NO_PVP,
	pvp = WORLD_TYPE_PVP,
	open = WORLD_TYPE_PVP,
	pvpe = WORLD_TYPE_PVP_ENFORCED,
	["pvp-enforced"] = WORLD_TYPE_PVP_ENFORCED,
	hardcore = WORLD_TYPE_PVP_ENFORCED
}

function onSay(player, words, param)
	if not StaffRoles.hasRole(player, StaffRoles.GOD) then
		return true
	end

	local cleanParam = string.trim(param or "")
	if cleanParam == "" then
		player:sendTextMessage(MESSAGE_STATUS_CONSOLE_BLUE, "[WorldType] Atual: " .. (labels[Game.getWorldType()] or "desconhecido"))
		return false
	end

	local nextType = wMap[cleanParam:lower()]
	if not nextType then
		player:sendCancelMessage("Uso: /worldtype [pvp | nopvp | pvpe]")
		return false
	end

	if logCommand then
		logCommand(player, words, param)
	end

	Game.setWorldType(nextType)
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "WorldType alterado para: " .. labels[nextType])
	return false
end