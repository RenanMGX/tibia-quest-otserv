function onSay(player, words, param)
	local function formatDuration(milliseconds)
		local seconds = math.floor(milliseconds / 1000)
		local days = math.floor(seconds / 86400)
		seconds = seconds - days * 86400
		local hours = math.floor(seconds / 3600)
		seconds = seconds - hours * 3600
		local minutes = math.floor(seconds / 60)
		seconds = seconds - minutes * 60

		local parts = {}
		if days > 0 then
			table.insert(parts, days .. "d")
		end
		if hours > 0 then
			table.insert(parts, hours .. "h")
		end
		if minutes > 0 then
			table.insert(parts, minutes .. "m")
		end
		if #parts == 0 then
			table.insert(parts, seconds .. "s")
		end
		return table.concat(parts, " ")
	end

	local uptime = getWorldUpTime()
	local uptimeHours = math.floor(uptime / 3600)
	local uptimeMinutes = math.floor((uptime - uptimeHours * 3600) / 60)

	local expDetails = ExpRate and ExpRate.getDetails(player) or nil
	local expBaseText = configManager.getNumber(configKeys.RATE_EXPERIENCE) .. "x"
	local expAtualText = Game.getExperienceStage(player:getLevel()) .. "x"
	local bonusParts = {}

	if expDetails then
		expBaseText = ExpRate.formatMultiplier(expDetails.stageMultiplier)
		expAtualText = ExpRate.formatMultiplier(expDetails.totalMultiplier)

		if expDetails.staminaMultiplier ~= 1 then
			table.insert(bonusParts, "Stamina " .. ExpRate.formatMultiplier(expDetails.staminaMultiplier))
		end
		if expDetails.bonusCardMultiplier > 1 then
			table.insert(bonusParts, "Exp Card " .. ExpRate.formatMultiplier(expDetails.bonusCardMultiplier))
		end
		if expDetails.rookLegacyMultiplier > 1 then
			table.insert(bonusParts, "Legado Rook " .. ExpRate.formatMultiplier(expDetails.rookLegacyMultiplier))
		end
		if expDetails.dailyExpMultiplier > 1 then
			table.insert(bonusParts, "Daily Reward " .. ExpRate.formatMultiplier(expDetails.dailyExpMultiplier))
		end
		if expDetails.happyHourMultiplier > 1 then
			table.insert(bonusParts, "Happy Hour " .. ExpRate.formatMultiplier(expDetails.happyHourMultiplier))
		end
		if expDetails.seasonalMultiplier > 1 then
			table.insert(bonusParts, "Evento Sazonal " .. ExpRate.formatMultiplier(expDetails.seasonalMultiplier))
		end
	end

	local expAtualLine = "\nExp atual: " .. expAtualText
	if #bonusParts > 0 then
		expAtualLine = expAtualLine .. " (" .. table.concat(bonusParts, ", ") .. ")"
	elseif expDetails and expDetails.isLockedRook8 then
		expAtualLine = expAtualLine .. " (Rookgaard Nv 8+ sem vocacao)"
	end

	local message = "Server Info:"
		.. "\nServer: " .. configManager.getString(configKeys.SERVER_NAME)
		.. "\nMundo: " .. configManager.getString(configKeys.WORLD_TYPE)
		.. "\nJogadores: " .. Game.getPlayerCount() .. "/" .. configManager.getNumber(configKeys.MAX_PLAYERS)
		.. "\nUptime: " .. uptimeHours .. "h " .. uptimeMinutes .. "m"
		.. "\nExp (stage): " .. expBaseText
		.. expAtualLine
		.. "\nSkill: " .. configManager.getNumber(configKeys.RATE_SKILL) .. "x"
		.. "\nMagic: " .. configManager.getNumber(configKeys.RATE_MAGIC) .. "x"
		.. "\nLoot: " .. configManager.getNumber(configKeys.RATE_LOOT) .. "x"
		.. "\nSpawn: " .. configManager.getNumber(configKeys.RATE_SPAWN) .. "x"
		.. "\nRed skull: " .. configManager.getNumber(configKeys.KILLS_TO_RED) .. " frags"
		.. "\nBlack skull: " .. configManager.getNumber(configKeys.KILLS_TO_BLACK) .. " frags"
		.. "\nPZ lock: " .. formatDuration(configManager.getNumber(configKeys.PZ_LOCKED))
		.. "\nPremium: " .. (configManager.getBoolean(configKeys.FREE_PREMIUM) and "Gratis" or "Normal")

	player:sendTextMessage(MESSAGE_STATUS_CONSOLE_BLUE, message)
	return false
end
