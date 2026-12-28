DailyReward = DailyReward or {}

local DAILY_RARE_BONUS_POOL = {
	{ id = 18408, name = "Prismatic Ring" },
	{ id = 26200, name = "Collar of Red Plasma" },
	{ id = 26198, name = "Collar of Blue Plasma" },
	{ id = 26199, name = "Collar of Green Plasma" },
	{ id = 2195,  name = "Boots of Haste" },
	{ id = 11302, name = "Zaoan Helmet" },
	{ id = 9778,  name = "Yalahari Mask" },
	{ id = 2514,  name = "Mastermind Shield" },
	{ id = 40201, name = "Zaoan Monk Robe" },
	{ id = 40209, name = "Eldritch Monk Boots" }
}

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
			title = "Dia 1 - Kit de Caça",
			shortDesc = "Poções do seu level/classe + runas e 15x Brown Mushroom",
			supplies = true,
			items = { {2789, 15} }
		},
		[2] = {
			title = "Dia 2 - Stamina & Token",
			shortDesc = "+1h Stamina, 1x Silver Token e 20x Brown Mushroom",
			staminaMinutes = 60,
			items = { {2789, 20}, {25172, 1} }
		},
		[3] = {
			title = "Dia 3 - Treino Intensivo",
			shortDesc = "+25% Skill/ML (60m) + Arma de Treino Básica da Classe",
			skillBoost = { percent = 25, minutes = 60 },
			trainingWeapon = true
		},
		[4] = {
			title = "Dia 4 - Impulso de XP",
			shortDesc = "+20% XP (60m) + 20k Gold + suprimentos da classe",
			xpBoost = { percent = 20, minutes = 60 },
			supplies = true,
			items = { {2160, 2} }
		},
		[5] = {
			title = "Dia 5 - Dia do Aventureiro",
			shortDesc = "+1h30 Stamina, kit completo de poções e 1x Golden Raid Token",
			staminaMinutes = 90,
			supplies = true,
			items = { {21399, 1} }
		},
		[6] = {
			title = "Dia 6 - Forja & Maestria",
			shortDesc = "+35% Skill/ML (90m) + 1x Gold Token + 2x Silver Token",
			skillBoost = { percent = 35, minutes = 90 },
			items = { {25377, 1}, {25172, 2} }
		},
		[7] = {
			title = "Dia 7 - Baú Semanal",
			shortDesc = "+30% XP (2h), +2h Stamina, 1x Mystery Box, 1x Token + chance de Equip Raro!",
			xpBoost = { percent = 30, minutes = 120 },
			staminaMinutes = 120,
			items = { {9074, 1}, {21399, 1}, {2789, 25} },
			rareRoll = true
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
		return 30
	elseif streak >= 14 then
		return 15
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

	if vocId == VOCATION_NONE then
		return { {7618, 15}, {7620, 10}, {2789, 15} }
	end

	local isSuper = (vocId >= 11 and vocId <= 19) or vocId == 22 or vocId == 23 or vocId == 24
	local isKnight = (vocId == 4 or vocId == 8 or vocId == 17 or vocId == 18)
	local isPaladin = (vocId == 3 or vocId == 7 or vocId == 15 or vocId == 16)
	local isMonk = (vocId == 20 or vocId == 21 or vocId == 22 or vocId == 23)

	if vocId == 24 then
		return { {36060, 15}, {36061, 15}, {36062, 15}, {2268, 25} }
	end

	if level < 50 then
		if isKnight then
			return { {7618, 30}, {7620, 15} }
		elseif isPaladin or isMonk then
			return { {7618, 25}, {7620, 20} }
		else
			return { {7620, 35}, {2268, 10} }
		end
	elseif level < 80 then
		if isKnight then
			return { {7588, 30}, {7589, 15} }
		elseif isPaladin or isMonk then
			return { {7588, 25}, {7589, 25} }
		else
			return { {7589, 35}, {2274, 20} }
		end
	elseif level < 130 then
		if isKnight then
			return { {7591, 30}, {7589, 20} }
		elseif isPaladin or isMonk then
			return { {8472, 30}, {7589, 20} }
		else
			return { {7590, 35}, {2268, 20} }
		end
	elseif level < 400 or not isSuper then
		if isKnight then
			local hpId = (level >= 200) and 26031 or 8473
			return { {hpId, 30}, {7589, 25} }
		elseif isPaladin or isMonk then
			return { {26030, 30}, {7589, 25} }
		else
			return { {26029, 35}, {2268, 25}, {2274, 25} }
		end
	else
		if isKnight then
			return { {36060, 15}, {26031, 20}, {7589, 25} }
		elseif isPaladin or isMonk then
			return { {36062, 15}, {26030, 20}, {7589, 25} }
		else
			return { {36061, 15}, {26029, 20}, {2268, 25}, {2274, 25} }
		end
	end
end

function DailyReward.getVocationTrainingWeapon(player)
	local vocId = player:getVocation():getId()
	if vocId == 4 or vocId == 8 or vocId == 17 or vocId == 18 or vocId == 24 then
		local sword = player:getSkillLevel(SKILL_SWORD)
		local axe = player:getSkillLevel(SKILL_AXE)
		local club = player:getSkillLevel(SKILL_CLUB)
		if axe >= sword and axe >= club then
			return 32125
		elseif club >= sword and club >= axe then
			return 32126
		end
		return 32124
	elseif vocId == 3 or vocId == 7 or vocId == 15 or vocId == 16 then
		return 32127
	elseif vocId >= 20 and vocId <= 23 then
		return 36064
	else
		return 32129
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

	player:setStorageValue(s.lastClaimDay, today)
	player:setStorageValue(s.streak, newStreak)
	player:setStorageValue(s.totalClaims, status.totalClaims + 1)
	if newStreak > status.bestStreak then
		player:setStorageValue(s.bestStreak, newStreak)
	end

	if reward.staminaMinutes and reward.staminaMinutes > 0 then
		local currentStamina = player:getStamina()
		local newStamina = math.min(DailyReward.config.maxStaminaMinutes, currentStamina + reward.staminaMinutes)
		player:setStamina(newStamina)
		received[#received + 1] = string.format("+%dmin Stamina", reward.staminaMinutes)
	end

	if reward.xpBoost then
		local totalMinutes = reward.xpBoost.minutes + extraMinutes
		local now = os.time()
		local currentUntil = math.max(now, player:getStorageValue(s.xpBoostUntil))
		local currentPercent = (currentUntil > now) and math.max(0, player:getStorageValue(s.xpBoostPercent)) or 0
		player:setStorageValue(s.xpBoostUntil, currentUntil + (totalMinutes * 60))
		player:setStorageValue(s.xpBoostPercent, math.max(currentPercent, reward.xpBoost.percent))
		received[#received + 1] = string.format("+%d%% XP por %d min", reward.xpBoost.percent, totalMinutes)
	end

	if reward.skillBoost then
		local totalMinutes = reward.skillBoost.minutes + extraMinutes
		local now = os.time()
		local currentUntil = math.max(now, player:getStorageValue(s.skillBoostUntil))
		local currentPercent = (currentUntil > now) and math.max(0, player:getStorageValue(s.skillBoostPercent)) or 0
		player:setStorageValue(s.skillBoostUntil, currentUntil + (totalMinutes * 60))
		player:setStorageValue(s.skillBoostPercent, math.max(currentPercent, reward.skillBoost.percent))
		received[#received + 1] = string.format("+%d%% Skill/ML por %d min", reward.skillBoost.percent, totalMinutes)
	end

	if reward.supplies then
		local supplies = DailyReward.getVocationSupplies(player)
		for i = 1, #supplies do
			local itemId, count = supplies[i][1], supplies[i][2]
			player:addItem(itemId, count, true)
			local itemType = ItemType(itemId)
			local name = itemType and (count > 1 and itemType:getPluralName() or itemType:getName()) or ("ID " .. itemId)
			received[#received + 1] = string.format("%dx %s", count, name)
		end
	end

	if reward.trainingWeapon then
		local twId = DailyReward.getVocationTrainingWeapon(player)
		local twItem = player:addItem(twId, 1, true)
		if twItem and TrainingWeapons and TrainingWeapons.config and TrainingWeapons.config[twId] then
			twItem:setAttribute(ITEM_ATTRIBUTE_CHARGES, TrainingWeapons.config[twId].maxCharges)
		end
		local itemType = ItemType(twId)
		received[#received + 1] = "1x " .. (itemType and itemType:getName() or ("Arma Treino " .. twId))
	end

	if reward.items then
		for i = 1, #reward.items do
			local itemId, count = reward.items[i][1], reward.items[i][2]
			player:addItem(itemId, count, true)
			local itemType = ItemType(itemId)
			local name = itemType and (count > 1 and itemType:getPluralName() or itemType:getName()) or ("ID " .. itemId)
			received[#received + 1] = string.format("%dx %s", count, name)
		end
	end

	if reward.rareRoll then
		local rarePct = (WorldEvents and WorldEvents.getPopulationProfile) and WorldEvents.getPopulationProfile().dailyRarePct or 5
		if math.random(1, 100) <= rarePct then
			local rare = DAILY_RARE_BONUS_POOL[math.random(1, #DAILY_RARE_BONUS_POOL)]
			player:addItem(rare.id, 1, true)
			received[#received + 1] = "BÔNUS RARO: 1x " .. rare.name
			Game.broadcastMessage(
				string.format("[DAILY REWARD] %s completou 7 dias e ganhou o bônus raro %s!", player:getName(), rare.name),
				MESSAGE_EVENT_ADVANCE
			)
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
