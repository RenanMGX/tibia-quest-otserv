local rewards = {
	{ weight = 25, id = 2160,  count = 2, name = "2x Crystal Coins (20k)",   rare = false },
	{ weight = 20, id = 2798,  count = 3, name = "3x Blood Herbs",             rare = false },
	{ weight = 18, id = 21399, count = 1, name = "1x Golden Raid Token",       rare = false },
	{ weight = 12, id = 2160,  count = 5, name = "5x Crystal Coins (50k)",   rare = false },
	{ weight = 10, id = 12544, count = 1, name = "Stamina Refill (42h)",       rare = false },
	{ weight = 8,  id = 8981,  count = 1, name = "Experience Card (12h)",      rare = false },
	{ weight = 3,  id = 2365,  count = 1, name = "Backpack of Holding",        rare = true },
	{ weight = 2,  id = 6132,  count = 1, name = "Pair of Soft Boots",         rare = true },
	{ weight = 1,  id = 24763, count = 1, name = "Rift Runner Mount Doll",     rare = true },
	{ weight = 1,  id = 26194, count = 1, name = "Vibrant Egg (Mount)",        rare = true }
}

local totalWeight = 0
for i = 1, #rewards do
	totalWeight = totalWeight + rewards[i].weight
end

function onUse(player, item, fromPosition, target, toPosition, isHotkey)
	local roll = math.random(1, totalWeight)
	local acc = 0
	local chosen = rewards[1]
	for i = 1, #rewards do
		acc = acc + rewards[i].weight
		if roll <= acc then
			chosen = rewards[i]
			break
		end
	end

	item:remove(1)
	player:addItem(chosen.id, chosen.count)
	player:getPosition():sendMagicEffect(chosen.rare and CONST_ME_FIREWORK_RED or CONST_ME_FIREWORK_BLUE)
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "[Mystery Box] Você abriu a caixa e ganhou: " .. chosen.name .. "!")

	if chosen.rare then
		Game.broadcastMessage(
			string.format("[MYSTERY BOX] %s teve muita sorte e tirou %s!", player:getName(), chosen.name),
			MESSAGE_EVENT_ADVANCE
		)
	end
	return true
end
