WorldEvents = WorldEvents or {
	happyHourUntil = 0,
	happyHourBonusPercent = 30,
	happyHourDurationSeconds = 60 * 60, -- 1 hora
	lotteryMinLevel = 20,
	mysteryBoxId = 9074,
	tokenId = 21399
}

local LOTTERY_RARE_GEAR = {
	{ id = 2195,  name = "Boots of Haste" },
	{ id = 11302, name = "Zaoan Helmet" },
	{ id = 2514,  name = "Mastermind Shield" },
	{ id = 9778,  name = "Yalahari Mask" },
	{ id = 12643, name = "Royal Scale Robe" },
	{ id = 8888,  name = "Master Archer's Armor" },
	{ id = 12642, name = "Royal Draken Mail" },
	{ id = 40201, name = "Zaoan Monk Robe" },
	{ id = 40209, name = "Eldritch Monk Boots" },
	{ id = 6132,  name = "Pair of Soft Boots" }
}

function WorldEvents.isHappyHourActive()
	if SystemToggles and not SystemToggles.isEnabled("happy_hour") then
		return false
	end
	return os.time() < WorldEvents.happyHourUntil
end

function WorldEvents.getHappyHourMultiplier()
	if WorldEvents.isHappyHourActive() then
		return 1 + (WorldEvents.happyHourBonusPercent / 100)
	end
	return 1
end

function WorldEvents.startHappyHour()
	if SystemToggles and not SystemToggles.isEnabled("happy_hour") then
		return false
	end

	WorldEvents.happyHourUntil = os.time() + WorldEvents.happyHourDurationSeconds
	Game.broadcastMessage(
		string.format("[HAPPY HOUR] Começou! Todos os jogadores ganham +%d%% de Experiência extra por 1 hora! Aproveite para caçar!", WorldEvents.happyHourBonusPercent),
		MESSAGE_STATUS_WARNING
	)

	addEvent(function()
		if os.time() >= WorldEvents.happyHourUntil then
			Game.broadcastMessage("[HAPPY HOUR] A Happy Hour de +30% XP foi encerrada. Até amanhã às 21:00!", MESSAGE_STATUS_WARNING)
		end
	end, WorldEvents.happyHourDurationSeconds * 1000)

	return true
end

function WorldEvents.getPopulationProfile()
	local seenAccounts = {}
	local candidates = {}
	local players = Game.getPlayers()

	for i = 1, #players do
		local p = players[i]
		if p and not p:getGroup():getAccess() and p:getLevel() >= WorldEvents.lotteryMinLevel then
			local accId = p:getAccountId()
			if not seenAccounts[accId] then
				seenAccounts[accId] = true
				candidates[#candidates + 1] = p
			end
		end
	end

	local count = #candidates
	local profile = {
		candidates = candidates,
		count = count,
		label = "Baixa População",
		winnerCount = 1,
		rareChancePct = 8,
		dailyRarePct = 8
	}

	if count >= 51 then
		profile.label = "Alta População"
		profile.winnerCount = 3
		profile.rareChancePct = 3
		profile.dailyRarePct = 3
	elseif count >= 16 then
		profile.label = "Média População"
		profile.winnerCount = 2
		profile.rareChancePct = 5
		profile.dailyRarePct = 5
	end

	profile.winnerCount = math.min(profile.winnerCount, count)
	return profile
end

local function enqueueLotteryPrize(winner, rank, profile)
	local items = {}
	local descParts = {}

	if rank == 1 then
		items[#items + 1] = { WorldEvents.mysteryBoxId, 1 }
		items[#items + 1] = { WorldEvents.tokenId, 1 }
		descParts[#descParts + 1] = "1x Mystery Box"
		descParts[#descParts + 1] = "1x Golden Raid Token"
		if profile.count <= 15 then
			items[#items + 1] = { 2160, 5 }
			descParts[#descParts + 1] = "5x Crystal Coin (50k)"
		end
	elseif rank == 2 then
		items[#items + 1] = { WorldEvents.mysteryBoxId, 1 }
		items[#items + 1] = { 25172, 2 }
		descParts[#descParts + 1] = "1x Mystery Box"
		descParts[#descParts + 1] = "2x Silver Token"
	else
		items[#items + 1] = { WorldEvents.tokenId, 1 }
		items[#items + 1] = { 2160, 3 }
		descParts[#descParts + 1] = "1x Golden Raid Token"
		descParts[#descParts + 1] = "3x Crystal Coin (30k)"
	end

	local droppedRareName = nil
	if rank == 1 and math.random(1, 100) <= profile.rareChancePct then
		local rare = LOTTERY_RARE_GEAR[math.random(1, #LOTTERY_RARE_GEAR)]
		items[#items + 1] = { rare.id, 1 }
		descParts[#descParts + 1] = "BONUS RARO: 1x " .. rare.name
		droppedRareName = rare.name
	end

	local prizeText = table.concat(descParts, " + ")
	if RewardConfirm then
		RewardConfirm.enqueue(winner, {
			uniqueKey = string.format("lottery_%d_%d", os.time(), rank),
			source = "lottery",
			title = string.format("Loteria Online (#%d)", rank),
			desc = prizeText,
			ttlSeconds = 180,
			items = items
		})
	else
		for _, pair in ipairs(items) do
			winner:addItem(pair[1], pair[2], true)
		end
	end

	return prizeText, droppedRareName
end

function WorldEvents.runLottery()
	if SystemToggles and not SystemToggles.isEnabled("online_lottery") then
		return false
	end

	local profile = WorldEvents.getPopulationProfile()
	local candidates = profile.candidates
	if #candidates == 0 then
		return false
	end

	local pool = {}
	for i = 1, #candidates do
		pool[i] = candidates[i]
	end

	local announcements = {}
	local rareAnnouncements = {}
	for rank = 1, profile.winnerCount do
		if #pool == 0 then
			break
		end
		local pickIdx = math.random(1, #pool)
		local winner = table.remove(pool, pickIdx)
		local prizeText, rareName = enqueueLotteryPrize(winner, rank, profile)
		announcements[#announcements + 1] = string.format("#%d %s (%s)", rank, winner:getName(), prizeText)
		if rareName then
			rareAnnouncements[#rareAnnouncements + 1] = string.format("%s tirou o bônus raro: %s", winner:getName(), rareName)
		end
	end

	Game.broadcastMessage(
		string.format("[LOTERIA ONLINE - %s | %d conta(s)] Sorteados: %s. Confirmem em até 3 min!",
			profile.label, profile.count, table.concat(announcements, " | ")),
		MESSAGE_STATUS_WARNING
	)
	if #rareAnnouncements > 0 then
		Game.broadcastMessage("[LOTERIA ONLINE - JACKPOT!] " .. table.concat(rareAnnouncements, "; ") .. "!", MESSAGE_EVENT_ADVANCE)
	end
	return true
end
