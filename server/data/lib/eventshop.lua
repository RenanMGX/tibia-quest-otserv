EventShop = EventShop or {}

EventShop.config = {
	modalId = 7850,
	tokenId = 21399, -- Golden Raid Token
	buttons = {
		buy = 1,
		close = 2
	},
	items = {
		{ id = 2268,  count = 100, cost = 1,  name = "Sudden Death Rune Pack",   desc = "100x runas SD para hunts solo e PvP" },
		{ id = 2274,  count = 150, cost = 1,  name = "Avalanche Rune Pack",      desc = "150x runas AoE de gelo para hunts em massa" },
		{ id = 2798,  count = 3,   cost = 1,  name = "Blood Herb",               desc = "3x Blood Herbs clássicas para decoração ou troca" },
		{ id = 9074,  count = 1,   cost = 2,  name = "Mystery Box (Sorte)",      desc = "Caixa com chance de Tokens, Exercise, Soft Boots, Equips Raros e Mounts" },
		{ id = 2160,  count = 10,  cost = 2,  name = "Crystal Coin (100k Gold)", desc = "100k em ouro para hunts, blessings e imbuements" },
		{ id = 25172, count = 5,   cost = 2,  name = "Silver Token",             desc = "5x Silver Tokens para trocas e progressão" },
		{ id = 2173,  count = 1,   cost = 2,  name = "Amulet of Loss",           desc = "Protege seus itens equipados ao morrer" },
		{ id = 5908,  count = 1,   cost = 2,  name = "Obsidian Knife",           desc = "Ferramenta para extrair couros e itens de criaturas" },
		{ id = 5942,  count = 1,   cost = 2,  name = "Blessed Wooden Stake",     desc = "Ferramenta para coletar dusts de vampiros e demons" },
		{ id = 25377, count = 3,   cost = 3,  name = "Gold Token",               desc = "3x Gold Tokens valiosos para imbuements e equip" },
		{ id = 12544, count = 1,   cost = 3,  name = "Stamina Refill (42h)",     desc = "Restaura imediatamente sua Stamina para 42h" },
		{ id = 8981,  count = 1,   cost = 4,  name = "Experience Card (12h)",    desc = "Ativa bônus de XP acumulável por 12 horas" },
		{ id = 18408, count = 1,   cost = 4,  name = "Prismatic Ring",           desc = "Anel de proteção física e energia (+Defesa)" },
		{ id = 21475, count = 1,   cost = 4,  name = "Pannier Backpack",         desc = "Backpack exclusiva (Vol: 20)" },
		{ id = 23666, count = 1,   cost = 5,  name = "Glooth Backpack",          desc = "Backpack moderna de alta capacidade (Vol: 20)" },
		{ id = 26200, count = 1,   cost = 5,  name = "Collar of Red Plasma",     desc = "Colar de combate (+Skill Sword/Axe/Club +Resist Física)" },
		{ id = 26198, count = 1,   cost = 5,  name = "Collar of Blue Plasma",    desc = "Colar arcano (+Magic Level +Proteção)" },
		{ id = 26199, count = 1,   cost = 5,  name = "Collar of Green Plasma",   desc = "Colar de precisão (+Distance +Proteção)" },
		{ id = 32384, count = 1,   cost = 5,  name = "Durable Exercise Sword",   desc = "21.600 cargas (6h) de treino de Sword Fighting" },
		{ id = 32385, count = 1,   cost = 5,  name = "Durable Exercise Axe",     desc = "21.600 cargas (6h) de treino de Axe Fighting" },
		{ id = 32386, count = 1,   cost = 5,  name = "Durable Exercise Club",    desc = "21.600 cargas (6h) de treino de Club Fighting" },
		{ id = 32387, count = 1,   cost = 5,  name = "Durable Exercise Bow",     desc = "21.600 cargas (6h) de treino de Distance Fighting" },
		{ id = 32388, count = 1,   cost = 5,  name = "Durable Exercise Wand",    desc = "21.600 cargas (6h) de treino de Magic Level" },
		{ id = 36065, count = 1,   cost = 5,  name = "Durable Exercise Knuckles",desc = "21.600 cargas (6h) de treino de Fist (Monk)" },
		{ id = 36073, count = 1,   cost = 5,  name = "Durable Exercise Shield",  desc = "21.600 cargas (6h) de treino de Shielding" },
		{ id = 2365,  count = 1,   cost = 6,  name = "Backpack of Holding",      desc = "Backpack leve com 24 slots (Vol: 24)" },
		{ id = 33318, count = 1,   cost = 6,  name = "Book Backpack",            desc = "Backpack temática (Vol: 22)" },
		{ id = 20620, count = 1,   cost = 8,  name = "Zaoan Chess Box",          desc = "Caixa especial de colecionador (Vol: 32)" },
		{ id = 6132,  count = 1,   cost = 10, name = "Pair of Soft Boots",       desc = "Bota clássica com regeneração contínua de HP e Mana" },
		{ id = 11302, count = 1,   cost = 10, name = "Zaoan Helmet",             desc = "Elmo forte (Arm 9 +5% proteção física)" },
		{ id = 9778,  count = 1,   cost = 10, name = "Yalahari Mask",            desc = "Máscara arcana para Mages (+2 Magic Level)" },
		{ id = 40209, count = 1,   cost = 11, name = "Eldritch Monk Boots",      desc = "Botas raras de Monk (+Fist Fighting e proteções)" },
		{ id = 12643, count = 1,   cost = 12, name = "Royal Scale Robe",         desc = "Armadura de Mages (+2 Magic Level e proteção Fire)" },
		{ id = 8888,  count = 1,   cost = 12, name = "Master Archer's Armor",    desc = "Armadura clássica de Paladins (+3 Distance Fighting)" },
		{ id = 12642, count = 1,   cost = 12, name = "Royal Draken Mail",        desc = "Armadura de Knights (Arm 16 +3 Shielding +5% Physical)" },
		{ id = 40201, count = 1,   cost = 12, name = "Zaoan Monk Robe",          desc = "Manto marcial para Monks (+Fist Fighting e defesa)" },
		{ id = 23588, count = 1,   cost = 5,  name = "Green Light",              desc = "Iluminação decorativa rara para house" },
		{ id = 3954,  count = 1,   cost = 5,  name = "Bear Doll",                desc = "Boneco colecionável clássico" },
		{ id = 24763, count = 1,   cost = 14, name = "Rift Runner Mount Doll",   desc = "Desbloqueia a montaria Rift Runner ao usar" },
		{ id = 26194, count = 1,   cost = 16, name = "Vibrant Egg (Mount)",      desc = "Desbloqueia montaria exclusiva de evento" }
	}
}

function EventShop.openWindow(player)
	if ServerModals and ServerModals.isClient(player) then return ServerModals.openTab(player, "eventshop") end
	local tokens = player:getItemCount(EventShop.config.tokenId)
	local header = string.format(
		"Seus Golden Raid Tokens: %d\nSelecione o item que deseja trocar com seus tokens de evento:",
		tokens
	)

	local window = ModalWindow(EventShop.config.modalId, "Event Shop - Troca de Tokens", header)
	for i = 1, #EventShop.config.items do
		local entry = EventShop.config.items[i]
		window:addChoice(i,
			string.format("%dx %s (%d Token%s) - %s", entry.count, entry.name, entry.cost, entry.cost > 1 and "s" or "", entry.desc))
	end

	window:addButton(EventShop.config.buttons.buy, "Trocar")
	window:addButton(EventShop.config.buttons.close, "Fechar")
	window:setDefaultEnterButton(EventShop.config.buttons.buy)
	window:setDefaultEscapeButton(EventShop.config.buttons.close)
	window:sendToPlayer(player)
end

function EventShop.buyItem(player, index)
	local entry = EventShop.config.items[index]
	if not entry then
		return false, "Item inválido."
	end

	local tokens = player:getItemCount(EventShop.config.tokenId)
	if tokens < entry.cost then
		return false,
			string.format("Você precisa de %d Golden Raid Token(s) para trocar por '%s' (você tem %d).", entry.cost,
				entry.name, tokens)
	end

	if not player:removeItem(EventShop.config.tokenId, entry.cost) then
		return false, "Não foi possível consumir seus Golden Raid Tokens."
	end

	local added = player:addItem(entry.id, entry.count, true)
	if added and TrainingWeapons and TrainingWeapons.config and TrainingWeapons.config[entry.id] then
		added:setAttribute(ITEM_ATTRIBUTE_CHARGES, TrainingWeapons.config[entry.id].maxCharges)
	end
	player:getPosition():sendMagicEffect(CONST_ME_FIREWORK_YELLOW)
	player:sendTextMessage(
		MESSAGE_EVENT_ADVANCE,
		string.format("[Event Shop] Você trocou %d Golden Raid Token(s) por %dx %s!", entry.cost, entry.count, entry.name)
	)
	return true
end
