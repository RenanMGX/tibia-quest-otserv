local STORAGE = 61398
function onSay(player, words, param)
	local hasAny = false
	local cur = math.max(player:getStorageValue(STORAGE) - os.time(), 0)
	if cur > 0 then
		hasAny = true
		local days = math.floor(cur / (60 * 60 * 24))
		cur = cur - days * 60 * 60 * 24
		local hours = math.floor(cur / (60 * 60))
		cur = cur - hours * 60 * 60
		local minutes = math.floor(cur / 60)
		player:sendTextMessage(MESSAGE_INFO_DESCR, string.format("You have %d days, %d hours and %d minutes left on Experience Card.", days, hours, minutes))
	end

	if DailyReward then
		local xpRem, xpPct = DailyReward.getXpBoostRemaining(player)
		if xpRem > 0 then
			hasAny = true
			player:sendTextMessage(
				MESSAGE_INFO_DESCR,
				string.format("[Daily Reward] XP Boost ativo: +%d%% (%s restantes).", xpPct, DailyReward.formatDuration(xpRem))
			)
		end

		local skillRem, skillPct = DailyReward.getSkillBoostRemaining(player)
		if skillRem > 0 then
			hasAny = true
			player:sendTextMessage(
				MESSAGE_INFO_DESCR,
				string.format("[Daily Reward] Bônus de Treino ativo: +%d%% (%s restantes).", skillPct, DailyReward.formatDuration(skillRem))
			)
		end
	end

	if not hasAny then
		player:sendTextMessage(MESSAGE_INFO_DESCR, "Você não possui nenhum bônus de experiência ou treino ativo no momento.")
	end
	return false
end
