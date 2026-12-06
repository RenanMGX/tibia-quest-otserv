local milestones = {
	{ level = 8,   storage = 99963, money = 2000,  msg = "Você recebeu 2.000 gold no banco por alcançar o nível 8!" },
	{ level = 40,  storage = 99964, money = 10000, msg = "Você recebeu 10.000 gold no banco por alcançar o nível 40!" },
	{ level = 50,  storage = 99965, money = 10000, msg = "Você recebeu 10.000 gold no banco por alcançar o nível 50!" },
	{ level = 75,  storage = 99966, money = 10000, msg = "Você recebeu 10.000 gold no banco por alcançar o nível 75!" },
	{ level = 100, storage = 99969, money = 40000, msg = "Você recebeu 40.000 gold no banco por alcançar o nível 100!" },
	{ level = 150, storage = 99970, itemId = 5942, msg = "Você recebeu 1 Blessed Wooden Stake por alcançar o nível 150!" },
	{ level = 200, storage = 99971, itemId = 2195, msg = "Você recebeu 1 Boots of Haste por alcançar o nível 200!" }
}

function onAdvance(player, skill, oldLevel, newLevel)
	if skill ~= SKILL_LEVEL then
		return true
	end

	local currentLevel = player:getLevel()
	for i = 1, #milestones do
		local m = milestones[i]
		if currentLevel >= m.level and player:getStorageValue(m.storage) ~= 1 then
			if m.money then
				player:setBankBalance(player:getBankBalance() + m.money)
			elseif m.itemId then
				player:addItem(m.itemId, 1)
			end
			player:setStorageValue(m.storage, 1)
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "[Recompensa de Nível] " .. m.msg)
		end
	end

	return true
end
