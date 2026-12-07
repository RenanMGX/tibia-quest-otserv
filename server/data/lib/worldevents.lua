WorldEvents = WorldEvents or {
	happyHourUntil = 0,
	happyHourBonusPercent = 30,
	happyHourDurationSeconds = 60 * 60, -- 1 hora
	lotteryMinLevel = 50,
	mysteryBoxId = 9074,
	tokenId = 21399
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

function WorldEvents.runLottery()
	if SystemToggles and not SystemToggles.isEnabled("online_lottery") then
		return false
	end

	local candidates = {}
	local players = Game.getPlayers()
	for i = 1, #players do
		local p = players[i]
		if p and not p:getGroup():getAccess() and p:getLevel() >= WorldEvents.lotteryMinLevel then
			candidates[#candidates + 1] = p
		end
	end

	if #candidates == 0 then
		return false
	end

	local winner = candidates[math.random(1, #candidates)]
	local prizeId = (math.random(1, 2) == 1) and WorldEvents.mysteryBoxId or WorldEvents.tokenId
	local prizeName = (prizeId == WorldEvents.mysteryBoxId) and "1x Mystery Box" or "1x Golden Raid Token"

	if RewardConfirm then
		RewardConfirm.enqueue(winner, {
			uniqueKey = "lottery_" .. os.time(),
			source = "lottery",
			title = "Loteria Online",
			desc = "Premio: " .. prizeName,
			ttlSeconds = 180,
			items = { { prizeId, 1 } }
		})
	else
		winner:addItem(prizeId, 1)
	end

	Game.broadcastMessage(
		string.format("[LOTERIA ONLINE] %s foi sorteado(a) entre %d jogadores (%s) e tem 3 minutos para confirmar com !confirmar!", winner:getName(), #candidates, prizeName),
		MESSAGE_STATUS_WARNING
	)
	return true
end
