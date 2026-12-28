-- Mystery Box calibrada com 1000 pontos base (progressão saudável + equipamentos raros equilibrados)
local EXERCISE_BY_VOCATION = {
	knight  = { {32384, "Durable Exercise Sword"}, {32385, "Durable Exercise Axe"}, {32386, "Durable Exercise Club"} },
	paladin = { {32387, "Durable Exercise Bow"} },
	mage    = { {32388, "Durable Exercise Wand"} },
	monk    = { {36065, "Durable Exercise Knuckles"} }
}

local RARE_GEAR_MID = {
	{ id = 2195,  name = "Boots of Haste" },
	{ id = 11302, name = "Zaoan Helmet" },
	{ id = 2514,  name = "Mastermind Shield" },
	{ id = 9778,  name = "Yalahari Mask" },
	{ id = 12643, name = "Royal Scale Robe" },
	{ id = 8888,  name = "Master Archer's Armor" },
	{ id = 12642, name = "Royal Draken Mail" },
	{ id = 40201, name = "Zaoan Monk Robe" },
	{ id = 40356, name = "Traditional Sai" },
	{ id = 18408, name = "Prismatic Ring" }
}

local RARE_GEAR_EPIC = {
	{ id = 15406, name = "Ornate Chestplate" },
	{ id = 15412, name = "Ornate Legs" },
	{ id = 15413, name = "Ornate Shield" },
	{ id = 15407, name = "Depth Lorica" },
	{ id = 18404, name = "Prismatic Armor" },
	{ id = 18399, name = "Gill Coat" },
	{ id = 40209, name = "Eldritch Monk Boots" },
	{ id = 40331, name = "Depth Claws" }
}

local BACKPACKS = {
	{ id = 2365,  name = "Backpack of Holding" },
	{ id = 23666, name = "Glooth Backpack" },
	{ id = 33318, name = "Book Backpack" }
}

local rewards = {
	{ weight = 220, kind = "tokens_gold_combo", name = "1x Golden Raid Token + 30k", rare = false },
	{ weight = 160, kind = "fixed", items = { {2160, 5} },  name = "5x Crystal Coins (50k)",    rare = false },
	{ weight = 120, kind = "fixed", items = { {25172, 4} }, name = "4x Silver Tokens",           rare = false },
	{ weight = 120, kind = "fixed", items = { {12544, 1} }, name = "Stamina Refill (42h)",       rare = false },
	{ weight = 110, kind = "fixed", items = { {8981, 1} },  name = "Experience Card (12h)",      rare = false },
	{ weight = 90,  kind = "fixed", items = { {25377, 2} }, name = "2x Gold Tokens",             rare = false },
	{ weight = 80,  kind = "exercise", name = "Durable Exercise Weapon",                          rare = false },
	{ weight = 30,  kind = "backpack", name = "Backpack Especial",                                rare = true },
	{ weight = 25,  kind = "gear_mid", name = "Equipamento Raro",                                 rare = true },
	{ weight = 18,  kind = "fixed", items = { {6132, 1} },  name = "Pair of Soft Boots",         rare = true },
	{ weight = 12,  kind = "gear_epic", name = "Equipamento Épico",                               rare = true },
	{ weight = 8,   kind = "fixed", items = { {24763, 1} }, name = "Rift Runner Mount Doll",     rare = true },
	{ weight = 7,   kind = "fixed", items = { {26194, 1} }, name = "Vibrant Egg (Mount)",        rare = true }
}

local totalWeight = 0
for i = 1, #rewards do
	totalWeight = totalWeight + rewards[i].weight
end

local function pickExerciseWeapon(player)
	local vocId = player:getVocation():getId()
	local pool = EXERCISE_BY_VOCATION.mage
	if vocId == 4 or vocId == 8 or vocId == 17 or vocId == 18 then
		pool = EXERCISE_BY_VOCATION.knight
	elseif vocId == 3 or vocId == 7 or vocId == 15 or vocId == 16 then
		pool = EXERCISE_BY_VOCATION.paladin
	elseif vocId >= 20 and vocId <= 23 then
		pool = EXERCISE_BY_VOCATION.monk
	end
	local choice = pool[math.random(1, #pool)]
	return choice[1], choice[2]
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

	local displayName = chosen.name
	if chosen.kind == "tokens_gold_combo" then
		player:addItem(21399, 1, true)
		player:addItem(2160, 3, true)
	elseif chosen.kind == "exercise" then
		local exId, exName = pickExerciseWeapon(player)
		local exItem = player:addItem(exId, 1, true)
		if exItem and TrainingWeapons and TrainingWeapons.config and TrainingWeapons.config[exId] then
			exItem:setAttribute(ITEM_ATTRIBUTE_CHARGES, TrainingWeapons.config[exId].maxCharges)
		end
		displayName = exName
	elseif chosen.kind == "backpack" then
		local bp = BACKPACKS[math.random(1, #BACKPACKS)]
		player:addItem(bp.id, 1, true)
		displayName = bp.name
	elseif chosen.kind == "gear_mid" then
		local g = RARE_GEAR_MID[math.random(1, #RARE_GEAR_MID)]
		player:addItem(g.id, 1, true)
		displayName = g.name
	elseif chosen.kind == "gear_epic" then
		local g = RARE_GEAR_EPIC[math.random(1, #RARE_GEAR_EPIC)]
		player:addItem(g.id, 1, true)
		displayName = g.name
	elseif chosen.items then
		for _, pair in ipairs(chosen.items) do
			player:addItem(pair[1], pair[2], true)
		end
	end

	player:getPosition():sendMagicEffect(chosen.rare and CONST_ME_FIREWORK_RED or CONST_ME_FIREWORK_BLUE)
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "[Mystery Box] Você abriu a caixa e ganhou: " .. displayName .. "!")

	if chosen.rare then
		Game.broadcastMessage(
			string.format("[MYSTERY BOX] %s teve sorte grande e tirou %s!", player:getName(), displayName),
			MESSAGE_EVENT_ADVANCE
		)
	end
	return true
end
