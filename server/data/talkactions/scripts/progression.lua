function onSay(player, words, param)
	if not Progression or (SystemToggles and not SystemToggles.isEnabled("progression_contracts")) then
		player:sendCancelMessage("Os Contratos Dinâmicos estão temporariamente desativados.")
		return false
	end

	local cleaned = string.trim(param or "")
	if cleaned == "" then
		Progression.openUI(player)
		return false
	end

	local parts = string.split(cleaned, " ")
	local action = (parts[1] or ""):lower()
	local arg = tonumber(parts[2] or "")

	if action == "claim" or action == "resgatar" then
		local any = false
		for i = 1, Progression.config.dailySlots do
			local ok = Progression.claimDailySlot(player, i)
			if ok then any = true end
		end
		local wOk = Progression.claimWeekly(player)
		if wOk then any = true end
		if not any then
			player:sendCancelMessage("Nenhum contrato ou expedição pronta para resgate.")
		end
		return false
	end

	if action == "reroll" or action == "trocar" then
		local ok, msg = Progression.rerollSlot(player, arg or 1)
		if not ok and msg then player:sendCancelMessage(msg) end
		return false
	end

	if action == "status" then
		local slots = Progression.getDailySlots(player)
		local weekly = Progression.getWeeklyState(player)
		player:sendTextMessage(MESSAGE_STATUS_CONSOLE_BLUE, "=== Contratos Diários ===")
		for i = 1, #slots do
			local sl = slots[i]
			local st = sl.done and "Resgatado" or (sl.ready and "PRONTA" or string.format("%d/%d", sl.kills, sl.required))
			player:sendTextMessage(MESSAGE_STATUS_CONSOLE_BLUE, string.format("  #%d %s: %s (%d XP)", i, sl.pool.name, st, sl.exp))
		end
		player:sendTextMessage(MESSAGE_STATUS_CONSOLE_BLUE, string.format("=== Expedição Semanal (%d XP) ===", weekly.exp))
		for i = 1, #weekly.biomes do
			local b = weekly.biomes[i]
			player:sendTextMessage(MESSAGE_STATUS_CONSOLE_BLUE, string.format("  - %s: %d/%d", b.pool.name, b.kills, b.required))
		end
		return false
	end

	player:sendTextMessage(MESSAGE_STATUS_CONSOLE_BLUE, "[Contratos] Uso: !contratos (abre painel), !contratos status, !contratos claim, !contratos reroll <1-3>.")
	return false
end
