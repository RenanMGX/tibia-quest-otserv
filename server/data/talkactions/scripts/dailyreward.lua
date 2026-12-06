local function sendStatus(player)
	local status = DailyReward.getStatus(player)
	local xpRem, xpPct = DailyReward.getXpBoostRemaining(player)
	local skillRem, skillPct = DailyReward.getSkillBoostRemaining(player)

	player:sendTextMessage(
		MESSAGE_STATUS_CONSOLE_BLUE,
		string.format("[Daily Reward] Sequência: %d dia(s) | Recorde: %d | Total resgatado: %d",
			status.currentStreak, status.bestStreak, status.totalClaims
		)
	)

	if status.canClaim then
		local reward = DailyReward.config.days[status.dayInCycle]
		player:sendTextMessage(
			MESSAGE_STATUS_CONSOLE_BLUE,
			string.format("[Daily Reward] Recompensa disponível: %s (%s). Use !daily claim para resgatar.", reward.title, reward.shortDesc)
		)
	else
		player:sendTextMessage(
			MESSAGE_STATUS_CONSOLE_BLUE,
			"[Daily Reward] Próxima recompensa disponível em " .. DailyReward.formatDuration(DailyReward.getSecondsUntilReset()) .. "."
		)
	end

	if xpRem > 0 then
		player:sendTextMessage(
			MESSAGE_STATUS_CONSOLE_BLUE,
			string.format("[Daily Reward] XP Boost ativo: +%d%% (%s restantes).", xpPct, DailyReward.formatDuration(xpRem))
		)
	end
	if skillRem > 0 then
		player:sendTextMessage(
			MESSAGE_STATUS_CONSOLE_BLUE,
			string.format("[Daily Reward] Bônus de Treino ativo: +%d%% (%s restantes).", skillPct, DailyReward.formatDuration(skillRem))
		)
	end
end

local function sendList(player)
	player:sendTextMessage(MESSAGE_STATUS_CONSOLE_BLUE, "=== Ciclo de 7 Dias - Daily Reward ===")
	for day = 1, 7 do
		local info = DailyReward.config.days[day]
		player:sendTextMessage(MESSAGE_STATUS_CONSOLE_BLUE, string.format("  %s: %s", info.title, info.shortDesc))
	end
	player:sendTextMessage(MESSAGE_STATUS_CONSOLE_BLUE, "Bônus de sequência: 14+ dias (+15 min nos boosts) | 30+ dias (+30 min nos boosts).")
end

function onSay(player, words, param)
	if not DailyReward or (SystemToggles and not SystemToggles.isEnabled("daily_reward")) then
		player:sendCancelMessage("O sistema de Daily Reward está temporariamente desativado pela administração.")
		return false
	end

	local action = string.trim(param or ""):lower()

	if action == "" then
		DailyReward.openWindow(player)
		return false
	end

	if action == "claim" or action == "resgatar" or action == "pegar" then
		local ok, msg = DailyReward.claim(player)
		if not ok then
			player:sendCancelMessage(msg)
		end
		return false
	end

	if action == "status" or action == "info" or action == "streak" then
		sendStatus(player)
		return false
	end

	if action == "list" or action == "lista" or action == "dias" then
		sendList(player)
		return false
	end

	player:sendTextMessage(MESSAGE_STATUS_CONSOLE_BLUE, "[Daily Reward] Comandos: !daily (abre janela), !daily claim (resgata direto), !daily status, !daily list.")
	return false
end
