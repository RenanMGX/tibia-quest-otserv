DailyReward = DailyReward or {}

DailyReward.config = {
	modalId = 7810,
	buttonClaim = 1,
	buttonClose = 2,
	maxStaminaMinutes = 42 * 60,
	storages = {
		lastClaimDay = 78100,
		streak = 78101,
		bestStreak = 78102,
		xpBoostUntil = 78103,
		xpBoostPercent = 78104,
		skillBoostUntil = 78105,
		skillBoostPercent = 78106,
		totalClaims = 78107
	},
	days = {
		[1] = {
			title = "Dia 1 - Kit de Suprimentos",
			shortDesc = "Poções da sua vocação",
			supplies = true
		},
		[2] = {
			title = "Dia 2 - Recarga de Stamina",
			shortDesc = "+30min Stamina e 10x Brown Mushroom",
			staminaMinutes = 30,
			items = { {2789, 10} }
		},
		[3] = {
			title = "Dia 3 - Bônus de Treino",
			shortDesc = "+15% Skill/ML por 45min",
			skillBoost = { percent = 15, minutes = 45 }
		},
		[4] = {
			title = "Dia 4 - XP Boost Temporário",
			shortDesc = "+15% XP por 45min",
			xpBoost = { percent = 15, minutes = 45 }
		},
		[5] = {
			title = "Dia 5 - Stamina + Suprimentos",
			shortDesc = "+1h Stamina e poções da vocação",
			staminaMinutes = 60,
			supplies = true
		},
		[6] = {
			title = "Dia 6 - Treino Avançado",
			shortDesc = "+20% Skill/ML por 1h",
			skillBoost = { percent = 20, minutes = 60 }
		},
		[7] = {
			title = "Dia 7 - Grande Prêmio Semanal",
			shortDesc = "+20% XP por 1h30, +1h Stamina e 25x Brown Mushroom",
			xpBoost = { percent = 20, minutes = 90 },
			staminaMinutes = 60,
			items = { {2789, 25} }
		}
	}
}

function DailyReward.getTodayIndex()
	local t = (SeasonalEvents and SeasonalEvents.getNowTable) and SeasonalEvents.getNowTable() or os.date("*t")
	local noon = os.time({
		year = t.year,
		month = t.month,
		day = t.day,
		hour = 12,
		min = 0,
		sec = 0
	})
	return math.floor(noon / 86400)
end

function DailyReward.getSecondsUntilReset()
	local t = (SeasonalEvents and SeasonalEvents.getNowTable) and SeasonalEvents.getNowTable() or os.date("*t")
	local elapsed = (t.hour * 3600) + (t.min * 60) + t.sec
	return math.max(0, 86400 - elapsed)
end

function DailyReward.formatDuration(seconds)
	seconds = math.max(0, math.floor(seconds or 0))
	local hours = math.floor(seconds / 3600)
	local minutes = math.floor((seconds % 3600) / 60)
	local secs = seconds % 60

	if hours > 0 then
		return string.format("%dh %02dmin", hours, minutes)
	elseif minutes > 0 then
		return string.format("%dmin %02ds", minutes, secs)
	end
	return string.format("%ds", secs)
end

function DailyReward.getExtraBoostMinutes(streak)
	if streak >= 30 then
		return 20
	elseif streak >= 14 then
		return 10
	end
	return 0
end

function DailyReward.getStatus(player)
	local s = DailyReward.config.storages
	local today = DailyReward.getTodayIndex()
	local lastDay = player:getStorageValue(s.lastClaimDay)
	local savedStreak = math.max(0, player:getStorageValue(s.streak))
	local bestStreak = math.max(0, player:getStorageValue(s.bestStreak))
	local totalClaims = math.max(0, player:getStorageValue(s.totalClaims))

	local canClaim = (lastDay < today)
	local currentStreak = 0
	local nextStreak = 1

	if lastDay >= today then
		currentStreak = savedStreak
		nextStreak = savedStreak
	elseif lastDay == today - 1 then
		currentStreak = savedStreak
		nextStreak = savedStreak + 1
	else
		currentStreak = 0
		nextStreak = 1
	end

	local dayInCycle = ((math.max(1, nextStreak) - 1) % 7) + 1

	return {
		canClaim = canClaim,
		currentStreak = currentStreak,
		nextStreak = nextStreak,
		dayInCycle = dayInCycle,
		bestStreak = bestStreak,
		totalClaims = totalClaims,
		extraBoostMinutes = DailyReward.getExtraBoostMinutes(nextStreak)
	}
end

function DailyReward.getVocationSupplies(player)
	local level = player:getLevel()
	local vocId = player:getVocation():getId()

	-- Sem vocacao (Rookgaard)
	if vocId == VOCATION_NONE then
		return { {8704, 10}, {2789, 15} } -- Small Health Potion + Brown Mushroom
	end

	local isKnight = (vocId == 4 or vocId == 8 or vocId == 17 or vocId == 18)
	local isPaladin = (vocId == 3 or vocId == 7 or vocId == 15 or vocId == 16)
	local isMonk = (vocId == 20 or vocId == 21 or vocId == 22 or vocId == 23)

	if level < 50 then
		if isKnight then
			return { {7618, 25}, {7620, 15} } -- Health Potion + Mana Potion
		elseif isPaladin or isMonk then
			return { {7618, 20}, {7620, 20} }
		else
			return { {7620, 30}, {2789, 15} } -- Mana Potion + Brown Mushroom
		end
	end

	if isKnight then
		return { {7588, 25}, {7620, 15} } -- Strong Health Potion + Mana Potion
	elseif isPaladin or isMonk then
		return { {7588, 20}, {7589, 20} } -- Strong Health + Strong Mana
	else
		return { {7589, 30}, {2268, 10} } -- Strong Mana + Sudden Death Rune
	end
end

function DailyReward.getXpBoostRemaining(player)
	local s = DailyReward.config.storages
	local remaining = player:getStorageValue(s.xpBoostUntil) - os.time()
	if remaining <= 0 then
		return 0, 0
	end
	local percent = math.max(0, player:getStorageValue(s.xpBoostPercent))
	return remaining, percent
end

function DailyReward.getSkillBoostRemaining(player)
	local s = DailyReward.config.storages
	local remaining = player:getStorageValue(s.skillBoostUntil) - os.time()
	if remaining <= 0 then
		return 0, 0
	end
	local percent = math.max(0, player:getStorageValue(s.skillBoostPercent))
	return remaining, percent
end

function DailyReward.getExpMultiplier(player)
	local remaining, percent = DailyReward.getXpBoostRemaining(player)
	if remaining > 0 and percent > 0 then
		return 1 + (percent / 100)
	end
	return 1
end

function DailyReward.getSkillMultiplier(player)
	local remaining, percent = DailyReward.getSkillBoostRemaining(player)
	if remaining > 0 and percent > 0 then
		return 1 + (percent / 100)
	end
	return 1
end

function DailyReward.claim(player)
	local status = DailyReward.getStatus(player)
	if not status.canClaim then
		return false, "Você já resgatou sua recompensa de hoje! Próximo resgate em " .. DailyReward.formatDuration(DailyReward.getSecondsUntilReset()) .. "."
	end

	local s = DailyReward.config.storages
	local today = DailyReward.getTodayIndex()
	local newStreak = status.nextStreak
	local dayInCycle = status.dayInCycle
	local reward = DailyReward.config.days[dayInCycle]
	local extraMinutes = DailyReward.getExtraBoostMinutes(newStreak)
	local received = {}

	-- Atualiza progresso do streak
	player:setStorageValue(s.lastClaimDay, today)
	player:setStorageValue(s.streak, newStreak)
	player:setStorageValue(s.totalClaims, status.totalClaims + 1)
	if newStreak > status.bestStreak then
		player:setStorageValue(s.bestStreak, newStreak)
	end

	-- Stamina
	if reward.staminaMinutes and reward.staminaMinutes > 0 then
		local currentStamina = player:getStamina()
		local newStamina = math.min(DailyReward.config.maxStaminaMinutes, currentStamina + reward.staminaMinutes)
		player:setStamina(newStamina)
		received[#received + 1] = string.format("+%d min de Stamina", reward.staminaMinutes)
	end

	-- XP Boost temporario
	if reward.xpBoost then
		local totalMinutes = reward.xpBoost.minutes + extraMinutes
		local now = os.time()
		local currentUntil = math.max(now, player:getStorageValue(s.xpBoostUntil))
		local currentPercent = (currentUntil > now) and math.max(0, player:getStorageValue(s.xpBoostPercent)) or 0
		player:setStorageValue(s.xpBoostUntil, currentUntil + (totalMinutes * 60))
		player:setStorageValue(s.xpBoostPercent, math.max(currentPercent, reward.xpBoost.percent))
		received[#received + 1] = string.format("+%d%% XP por %d min", reward.xpBoost.percent, totalMinutes)
	end

	-- Skill / ML Boost temporario
	if reward.skillBoost then
		local totalMinutes = reward.skillBoost.minutes + extraMinutes
		local now = os.time()
		local currentUntil = math.max(now, player:getStorageValue(s.skillBoostUntil))
		local currentPercent = (currentUntil > now) and math.max(0, player:getStorageValue(s.skillBoostPercent)) or 0
		player:setStorageValue(s.skillBoostUntil, currentUntil + (totalMinutes * 60))
		player:setStorageValue(s.skillBoostPercent, math.max(currentPercent, reward.skillBoost.percent))
		received[#received + 1] = string.format("+%d%% Skill/ML por %d min", reward.skillBoost.percent, totalMinutes)
	end

	-- Suprimentos por vocacao
	if reward.supplies then
		local supplies = DailyReward.getVocationSupplies(player)
		for i = 1, #supplies do
			local itemId, count = supplies[i][1], supplies[i][2]
			player:addItem(itemId, count)
			local itemType = ItemType(itemId)
			local name = itemType and (count > 1 and itemType:getPluralName() or itemType:getName()) or ("ID " .. itemId)
			received[#received + 1] = string.format("%dx %s", count, name)
		end
	end

	-- Itens fixos do dia
	if reward.items then
		for i = 1, #reward.items do
			local itemId, count = reward.items[i][1], reward.items[i][2]
			player:addItem(itemId, count)
			local itemType = ItemType(itemId)
			local name = itemType and (count > 1 and itemType:getPluralName() or itemType:getName()) or ("ID " .. itemId)
			received[#received + 1] = string.format("%dx %s", count, name)
		end
	end

	player:getPosition():sendMagicEffect(CONST_ME_FIREWORK_YELLOW)

	local summary = string.format(
		"[Daily Reward] %s resgatado (Sequência: %d dia(s))! Você recebeu: %s.",
		reward.title,
		newStreak,
		table.concat(received, ", ")
	)
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, summary)
	return true, summary
end

function DailyReward.openWindow(player)
	if ServerModals and ServerModals.isClient(player) then return ServerModals.openTab(player, "daily") end
	local status = DailyReward.getStatus(player)
	local xpRem, xpPct = DailyReward.getXpBoostRemaining(player)
	local skillRem, skillPct = DailyReward.getSkillBoostRemaining(player)

	local lines = {
		string.format("Sequência atual: %d dia(s) | Recorde: %d dia(s)", status.currentStreak, status.bestStreak)
	}

	if status.canClaim then
		local reward = DailyReward.config.days[status.dayInCycle]
		lines[#lines + 1] = "Disponível hoje: " .. reward.title .. " (" .. reward.shortDesc .. ")"
		if status.extraBoostMinutes > 0 then
			lines[#lines + 1] = string.format("Bônus de fidelidade ativo: +%d min nos boosts!", status.extraBoostMinutes)
		end
	else
		lines[#lines + 1] = "Recompensa de hoje já resgatada! Próxima em " .. DailyReward.formatDuration(DailyReward.getSecondsUntilReset()) .. "."
	end

	if xpRem > 0 then
		lines[#lines + 1] = string.format("XP Boost ativo: +%d%% (%s restantes)", xpPct, DailyReward.formatDuration(xpRem))
	end
	if skillRem > 0 then
		lines[#lines + 1] = string.format("Treino Boost ativo: +%d%% (%s restantes)", skillPct, DailyReward.formatDuration(skillRem))
	end

	local window = ModalWindow(
		DailyReward.config.modalId,
		"Daily Reward - Recompensa Diária",
		table.concat(lines, "\n")
	)

	for day = 1, 7 do
		local info = DailyReward.config.days[day]
		local prefix = "   "
		if status.canClaim and day == status.dayInCycle then
			prefix = ">> "
		elseif (not status.canClaim and day <= status.dayInCycle) or (status.canClaim and day < status.dayInCycle) then
			prefix = "[OK] "
		end
		window:addChoice(day, prefix .. info.title .. ": " .. info.shortDesc)
	end

	if status.canClaim then
		window:addButton(DailyReward.config.buttonClaim, "Resgatar")
		window:setDefaultEnterButton(DailyReward.config.buttonClaim)
	end
	window:addButton(DailyReward.config.buttonClose, "Fechar")
	window:setDefaultEscapeButton(DailyReward.config.buttonClose)

	window:sendToPlayer(player)
end
