EventShop = EventShop or {}

EventShop.config = {
	modalId = 7850,
	tokenId = 21399, -- Golden Raid Token
	buttons = {
		buy = 1,
		close = 2
	},
	items = {
		{ id = 2798,  count = 3,  cost = 1,  name = "3x Blood Herb",           desc = "Item clássico de decoração/troca" },
		{ id = 9074,  count = 1,  cost = 2,  name = "Mystery Box (Sorte)",     desc = "Caixa surpresa com chance de Soft Boots e Mounts!" },
		{ id = 2160,  count = 10, cost = 2,  name = "100k Gold (10x Crystal)", desc = "Dinheiro extra para hunts ou imbuements" },
		{ id = 5908,  count = 1,  cost = 2,  name = "Obsidian Knife",          desc = "Ferramenta para extrair itens raros de monstros" },
		{ id = 5942,  count = 1,  cost = 2,  name = "Blessed Wooden Stake",    desc = "Ferramenta para coletar dusts de vampiros e demons" },
		{ id = 12544, count = 1,  cost = 3,  name = "Stamina Refill (42h)",    desc = "Restaura sua Stamina para 42h ao usar" },
		{ id = 8981,  count = 1,  cost = 4,  name = "Experience Card (12h)",   desc = "Ativa bônus de XP temporário por 12 horas" },
		{ id = 21475, count = 1,  cost = 5,  name = "Pannier Backpack",        desc = "Backpack exclusiva (Vol: 20)" },
		{ id = 2365,  count = 1,  cost = 6,  name = "Backpack of Holding",     desc = "Backpack leve com 24 slots (Vol: 24)" },
		{ id = 23588, count = 1,  cost = 5,  name = "Green Light",             desc = "Iluminação decorativa rara para house" },
		{ id = 13030, count = 1,  cost = 5,  name = "Draken Doll",             desc = "Boneco colecionável raro" },
		{ id = 3954,  count = 1,  cost = 5,  name = "Bear Doll",               desc = "Boneco colecionável clássico" },
		{ id = 20620, count = 1,  cost = 8,  name = "Zaoan Chess Box",         desc = "Caixa especial de colecionador (Vol: 32)" },
		{ id = 6132,  count = 1,  cost = 10, name = "Pair of Soft Boots",      desc = "Regeneração contínua de vida e mana" },
		{ id = 24763, count = 1,  cost = 12, name = "Rift Runner Mount Doll",  desc = "Desbloqueia a montaria Rift Runner ao usar" },
		{ id = 26194, count = 1,  cost = 15, name = "Vibrant Egg (Mount)",     desc = "Desbloqueia montaria exclusiva de evento" }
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
			string.format("%s (%d Token%s) - %s", entry.name, entry.cost, entry.cost > 1 and "s" or "", entry.desc))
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

	player:addItem(entry.id, entry.count)
	player:getPosition():sendMagicEffect(CONST_ME_FIREWORK_YELLOW)
	player:sendTextMessage(
		MESSAGE_EVENT_ADVANCE,
		string.format("[Event Shop] Você trocou %d Golden Raid Token(s) por %s!", entry.cost, entry.name)
	)
	return true
end
