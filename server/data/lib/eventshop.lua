EventShop = EventShop or {}

EventShop.config = {
	modalId = 7850,
	tokenId = 21399, -- Golden Raid Token
	buttons = {
		buy = 1,
		close = 2
	},
	items = {
		{ id = 12544, count = 1, cost = 3, name = "Stamina Refill (42h)",   desc = "Restaura sua Stamina para 42h ao usar" },
		{ id = 2798,  count = 3, cost = 1, name = "3x Blood Herb",          desc = "Item clássico de decoração/troca" },
		{ id = 21475, count = 1, cost = 5, name = "Pannier Backpack",       desc = "Backpack exclusiva (Vol: 20)" },
		{ id = 23588, count = 1, cost = 5, name = "Green Light",            desc = "Iluminação decorativa para house" },
		{ id = 13030, count = 1, cost = 5, name = "Draken Doll",            desc = "Boneco colecionável raro" },
		{ id = 3954,  count = 1, cost = 5, name = "Bear Doll",              desc = "Boneco colecionável clássico" },
		{ id = 20620, count = 1, cost = 8, name = "Zaoan Chess Box",        desc = "Caixa especial de colecionador (Vol: 32)" }
	}
}

function EventShop.openWindow(player)
	local tokens = player:getItemCount(EventShop.config.tokenId)
	local header = string.format(
		"Seus Golden Raid Tokens: %d\nSelecione o item que deseja trocar com seus tokens de evento:",
		tokens
	)

	local window = ModalWindow(EventShop.config.modalId, "Event Shop - Troca de Tokens", header)
	for i = 1, #EventShop.config.items do
		local entry = EventShop.config.items[i]
		window:addChoice(i, string.format("%s (%d Token%s) - %s", entry.name, entry.cost, entry.cost > 1 and "s" or "", entry.desc))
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
		return false, string.format("Você precisa de %d Golden Raid Token(s) para trocar por '%s' (você tem %d).", entry.cost, entry.name, tokens)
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
