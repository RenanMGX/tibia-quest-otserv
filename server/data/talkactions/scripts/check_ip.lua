function onSay(player, words, param)
	if not StaffRoles.hasRole(player, StaffRoles.GAMEMASTER) then
		return true
	end

	local cleanParam = string.trim(param or "")
	if cleanParam == "" then
		player:sendCancelMessage("Uso: /checkip <ip ou jogador online>")
		return false
	end

	if logCommand then
		logCommand(player, words, param)
	end

	local targetIpStr = cleanParam
	local targetPlayer = Player(cleanParam)
	if targetPlayer then
		targetIpStr = Game.convertIpToString(targetPlayer:getIp())
	elseif not cleanParam:match("^%d+%.%d+%.%d+%.%d+$") then
		player:sendCancelMessage("Jogador '" .. cleanParam .. "' não encontrado e IP inválido. Uso: /checkip <ip ou jogador online>.")
		return false
	end

	local matches = {}
	for _, p in ipairs(Game.getPlayers()) do
		if Game.convertIpToString(p:getIp()) == targetIpStr then
			matches[#matches + 1] = string.format("%s [Lv %d]", p:getName(), p:getLevel())
		end
	end

	player:sendTextMessage(
		MESSAGE_STATUS_CONSOLE_BLUE,
		string.format("[CheckIP %s] (%d online): %s", targetIpStr, #matches, #matches > 0 and table.concat(matches, ", ") or "Nenhum")
	)
	return false
end