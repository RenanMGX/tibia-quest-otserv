function onSay(player, words, param)
	if not StaffRoles.hasRole(player, StaffRoles.GAMEMASTER) then
		return true
	end

	local cleanParam = string.trim(param or "")
	local target = cleanParam ~= "" and Player(cleanParam) or player
	if not target then
		player:sendCancelMessage("Jogador '" .. cleanParam .. "' não encontrado ou offline.")
		return false
	end

	if not StaffRoles.canActOnTarget(player, target, true) then
		player:sendCancelMessage("Você não tem permissão para consultar este jogador.")
		return false
	end

	if logCommand then
		logCommand(player, words, param)
	end

	local active = {}
	for i = 1, 8 do
		if target:hasBlessing(i) then
			active[#active + 1] = tostring(i)
		end
	end

	player:sendTextMessage(
		MESSAGE_STATUS_CONSOLE_BLUE,
		string.format(
			"[BlessInfo %s] Ativas (%d/8): [%s] | Normais: %d/5 | Risco de drop: %d%%",
			target:getName(),
			#active,
			#active > 0 and table.concat(active, ", ") or "nenhuma",
			target:getBlessings(),
			target:getLossPercent()
		)
	)
	return false
end