local milestones = {
	{ level = 8,   storage = 99963, money = 1000,  msg = "1.000 gold no banco por alcancar o nivel 8" },
	{ level = 40,  storage = 99964, money = 5000,  msg = "5.000 gold no banco por alcancar o nivel 40" },
	{ level = 50,  storage = 99965, money = 5000,  msg = "5.000 gold no banco por alcancar o nivel 50" },
	{ level = 75,  storage = 99966, money = 7500,  msg = "7.500 gold no banco por alcancar o nivel 75" },
	{ level = 100, storage = 99969, money = 20000, msg = "20.000 gold no banco por alcancar o nivel 100" },
	{ level = 150, storage = 99970, itemId = 5942, msg = "1x Blessed Wooden Stake por alcancar o nivel 150" },
	{ level = 200, storage = 99971, itemId = 2195, msg = "1x Boots of Haste por alcancar o nivel 200" }
}

function onAdvance(player, skill, oldLevel, newLevel)
	if skill ~= SKILL_LEVEL then
		return true
	end

	local currentLevel = player:getLevel()
	for i = 1, #milestones do
		local m = milestones[i]
		if currentLevel >= m.level and player:getStorageValue(m.storage) ~= 1 then
			if RewardConfirm then
				RewardConfirm.enqueue(player, {
					uniqueKey = "level_" .. m.level,
					source = "level_milestone",
					title = "Recompensa de Nivel " .. m.level,
					desc = m.msg,
					gold = m.money or 0,
					items = m.itemId and { { m.itemId, 1 } } or nil,
					storageToMark = m.storage
				})
			else
				if m.money then
					player:setBankBalance(player:getBankBalance() + m.money)
				elseif m.itemId then
					player:addItem(m.itemId, 1)
				end
				player:setStorageValue(m.storage, 1)
				player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "[Recompensa de Nivel] " .. m.msg)
			end
		end
	end

	return true
end
