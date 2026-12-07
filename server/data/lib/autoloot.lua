AutoLoot = AutoLoot or {}

AutoLoot.config = {
	storages = {
		enabled = 78000,   -- -1 ou 1 = ativo, 0 = desativado
		gold = 78001,      -- 1 = coleta gold/platinum/crystal automaticamente
		messages = 78003,  -- -1 ou 1 = mostra avisos no chat, 0 = silencioso
		effect = 78004,    -- -1 ou 1 = efeito visual no corpo ao coletar, 0 = desativado
		slotStart = 78010  -- 78010 .. 78059 (ate 50 slots)
	},
	maxSlotsFree = 30,
	maxSlotsPremium = 50,
	scanDelayMs = 100,
	coins = {
		[2148] = 1,      -- gold coin
		[2152] = 100,    -- platinum coin
		[2160] = 10000   -- crystal coin
	},
	modals = {
		main = 7870,
		list = 7871,
		backpack = 7872,
		categories = 7873,
		categoryItems = 7874,
		confirmClear = 7875,
		help = 7876
	},
	buttons = {
		primary = 1,
		secondary = 2,
		back = 3,
		close = 4
	}
}

AutoLoot.categories = {
	{
		name = "Joias & Valiosos",
		items = {
			"small diamond", "small sapphire", "small ruby", "small emerald",
			"small amethyst", "small topaz", "talon", "white pearl", "black pearl",
			"giant shimmering pearl", "gold ingot", "yellow gem", "blue gem",
			"red gem", "green gem", "violet gem"
		}
	},
	{
		name = "Creature Products",
		items = {
			"vampire teeth", "bloody pincers", "piece of dead brain", "protective charm",
			"sabretooth", "silencer claws", "rope belt", "elven scouting glass",
			"elven hoof", "acorn", "green dragon leather", "red dragon leather",
			"minotaur leather", "lizard leather", "hardened bone", "ape fur",
			"bat wing", "chicken feather", "honeycomb", "spider silk",
			"flask of embalming fluid", "gloom wolf fur", "mystical hourglass",
			"cultish robe", "cultish mask"
		}
	},
	{
		name = "Equipamentos de Hunt",
		items = {
			"dragon shield", "medusa shield", "tower shield", "vampire shield",
			"mastermind shield", "crown armor", "knight armor", "golden armor",
			"crown legs", "knight legs", "boots of haste", "royal helmet",
			"crusader helmet", "warrior helmet", "fire sword", "bright sword",
			"giant sword", "dragon lance", "skull staff", "wand of inferno"
		}
	},
	{
		name = "Potions & Runas",
		items = {
			"health potion", "strong health potion", "great health potion",
			"ultimate health potion", "mana potion", "strong mana potion",
			"great mana potion", "great spirit potion", "ultimate spirit potion",
			"sudden death rune", "avalanche rune", "great fireball rune",
			"thunderstorm rune", "stone shower rune"
		}
	},
	{
		name = "Aneis & Amuletos",
		items = {
			"time ring", "stealth ring", "dwarven ring", "life ring",
			"ring of healing", "might ring", "energy ring", "sword ring",
			"axe ring", "club ring", "platinum amulet", "stone skin amulet",
			"elven amulet", "garlic necklace"
		}
	}
}

AutoLoot.sessionChoices = AutoLoot.sessionChoices or {}

function AutoLoot.isEnabled(player)
	return player:getStorageValue(AutoLoot.config.storages.enabled) ~= 0
end

function AutoLoot.setEnabled(player, enabled)
	player:setStorageValue(AutoLoot.config.storages.enabled, enabled and 1 or 0)
end

function AutoLoot.isGoldEnabled(player)
	return player:getStorageValue(AutoLoot.config.storages.gold) == 1
end

function AutoLoot.setGoldEnabled(player, enabled)
	player:setStorageValue(AutoLoot.config.storages.gold, enabled and 1 or 0)
end

function AutoLoot.isMessagesEnabled(player)
	return player:getStorageValue(AutoLoot.config.storages.messages) ~= 0
end

function AutoLoot.setMessagesEnabled(player, enabled)
	player:setStorageValue(AutoLoot.config.storages.messages, enabled and 1 or 0)
end

function AutoLoot.isEffectEnabled(player)
	return player:getStorageValue(AutoLoot.config.storages.effect) ~= 0
end

function AutoLoot.setEffectEnabled(player, enabled)
	player:setStorageValue(AutoLoot.config.storages.effect, enabled and 1 or 0)
end

function AutoLoot.getMaxSlots(player)
	if player:isPremium() then
		return AutoLoot.config.maxSlotsPremium
	end
	return AutoLoot.config.maxSlotsFree
end

function AutoLoot.getList(player)
	local items = {}
	local maxSlots = AutoLoot.getMaxSlots(player)
	local startStorage = AutoLoot.config.storages.slotStart

	for i = 0, maxSlots - 1 do
		local itemId = player:getStorageValue(startStorage + i)
		if itemId > 0 then
			items[#items + 1] = itemId
		end
	end
	return items
end

function AutoLoot.getListSet(player)
	local set = {}
	local items = AutoLoot.getList(player)
	for i = 1, #items do
		set[items[i]] = true
	end
	return set
end

function AutoLoot.findItemSlot(player, itemId)
	local maxSlots = AutoLoot.config.maxSlotsPremium
	local startStorage = AutoLoot.config.storages.slotStart

	for i = 0, maxSlots - 1 do
		if player:getStorageValue(startStorage + i) == itemId then
			return startStorage + i
		end
	end
	return nil
end

function AutoLoot.findEmptySlot(player)
	local maxSlots = AutoLoot.getMaxSlots(player)
	local startStorage = AutoLoot.config.storages.slotStart

	for i = 0, maxSlots - 1 do
		if player:getStorageValue(startStorage + i) <= 0 then
			return startStorage + i
		end
	end
	return nil
end

function AutoLoot.resolveItemType(query)
	if not query then
		return nil
	end

	local cleaned = string.trim(tostring(query))
	if cleaned == "" then
		return nil
	end

	local numericId = tonumber(cleaned)
	local itemType = ItemType(numericId or cleaned)
	if not itemType or itemType:getId() == 0 then
		return nil
	end

	local name = itemType:getName()
	if not name or name == "" then
		return nil
	end

	return itemType
end

function AutoLoot.isLootableItemType(itemType)
	if not itemType or itemType:getId() == 0 then
		return false
	end

	if not itemType:isMovable() then
		return false
	end

	if itemType:isCorpse() or itemType:isDoor() then
		return false
	end

	return true
end

function AutoLoot.addItem(player, query)
	local itemType = AutoLoot.resolveItemType(query)
	if not itemType then
		return false, "Item não encontrado. Informe o nome exato em inglês ou o ID do item (ex: !autoloot add dragon shield)."
	end

	local itemId = itemType:getId()
	if AutoLoot.config.coins[itemId] then
		return false, "Moedas não precisam ocupar espaço na lista! Use !autoloot gold (ou o menu gráfico) para coletar gold, platinum e crystal automaticamente."
	end

	if not AutoLoot.isLootableItemType(itemType) then
		return false, string.format("O item '%s' (ID: %d) não pode ser adicionado ao AutoLoot.", itemType:getName(), itemId)
	end

	if AutoLoot.findItemSlot(player, itemId) then
		return false, string.format("O item '%s' (ID: %d) já está na sua lista de AutoLoot.", itemType:getName(), itemId)
	end

	local emptySlot = AutoLoot.findEmptySlot(player)
	if not emptySlot then
		return false, string.format("Sua lista está cheia (%d/%d itens). Remova algum item antes de adicionar outro.", AutoLoot.getMaxSlots(player), AutoLoot.getMaxSlots(player))
	end

	player:setStorageValue(emptySlot, itemId)
	return true, string.format("Item '%s' (ID: %d) adicionado ao AutoLoot.", itemType:getName(), itemId)
end

function AutoLoot.removeItem(player, query)
	local itemType = AutoLoot.resolveItemType(query)
	local itemId = itemType and itemType:getId() or tonumber(string.trim(tostring(query or "")))
	if not itemId or itemId <= 0 then
		return false, "Item não encontrado. Informe o nome ou ID do item que deseja remover."
	end

	local slot = AutoLoot.findItemSlot(player, itemId)
	if not slot then
		local displayName = itemType and itemType:getName() or tostring(itemId)
		return false, string.format("O item '%s' não está na sua lista de AutoLoot.", displayName)
	end

	player:setStorageValue(slot, -1)
	local displayName = itemType and itemType:getName() or ("ID " .. itemId)
	return true, string.format("Item '%s' (ID: %d) removido da sua lista de AutoLoot.", displayName, itemId)
end

function AutoLoot.clearList(player)
	local removed = 0
	local startStorage = AutoLoot.config.storages.slotStart

	for i = 0, AutoLoot.config.maxSlotsPremium - 1 do
		local storageKey = startStorage + i
		if player:getStorageValue(storageKey) > 0 then
			player:setStorageValue(storageKey, -1)
			removed = removed + 1
		end
	end
	return removed
end

local function collectBackpackItemsRecursive(container, listSet, seen, outItems, depth)
	if not container or depth > 6 or #outItems >= 100 then
		return
	end

	local size = container:getSize()
	for i = 0, size - 1 do
		local item = container:getItem(i)
		if item then
			local itemId = item:getId()
			local itemType = item:getType()
			if not seen[itemId] and not listSet[itemId] and not AutoLoot.config.coins[itemId] and AutoLoot.isLootableItemType(itemType) then
				local name = itemType:getName()
				if name and name ~= "" then
					seen[itemId] = true
					outItems[#outItems + 1] = {
						id = itemId,
						name = name
					}
					if #outItems >= 100 then
						return
					end
				end
			end

			if item:isContainer() then
				collectBackpackItemsRecursive(item, listSet, seen, outItems, depth + 1)
				if #outItems >= 100 then
					return
				end
			end
		end
	end
end

function AutoLoot.getBackpackLootableItems(player)
	local result = {}
	local backpack = player:getSlotItem(CONST_SLOT_BACKPACK)
	if not backpack or not backpack:isContainer() then
		return result
	end

	local listSet = AutoLoot.getListSet(player)
	local seen = {}
	collectBackpackItemsRecursive(backpack, listSet, seen, result, 1)

	table.sort(result, function(a, b)
		return a.name:lower() < b.name:lower()
	end)
	return result
end

local function getItemDisplayName(itemId)
	local itemType = ItemType(itemId)
	if itemType and itemType:getName() ~= "" then
		return itemType:getName()
	end
	return "ID " .. itemId
end

local function formatFlag(flag)
	return flag and "ATIVADO" or "DESATIVADO"
end

local function buildHeaderText(player, feedbackMsg)
	local items = AutoLoot.getList(player)
	local maxSlots = AutoLoot.getMaxSlots(player)
	local tierLabel = player:isPremium() and "Premium" or "Free"

	local lines = {}
	if feedbackMsg and feedbackMsg ~= "" then
		lines[#lines + 1] = ">> " .. feedbackMsg
		lines[#lines + 1] = ""
	end

	lines[#lines + 1] = string.format("Status: %s | Moedas: %s", formatFlag(AutoLoot.isEnabled(player)), formatFlag(AutoLoot.isGoldEnabled(player)))
	lines[#lines + 1] = string.format("Avisos: %s | Efeito: %s", formatFlag(AutoLoot.isMessagesEnabled(player)), formatFlag(AutoLoot.isEffectEnabled(player)))
	lines[#lines + 1] = string.format("Slots: %d/%d (%s)", #items, maxSlots, tierLabel)
	return table.concat(lines, "\n")
end

function AutoLoot.openMainWindow(player, feedbackMsg)
	local items = AutoLoot.getList(player)
	local maxSlots = AutoLoot.getMaxSlots(player)
	local header = buildHeaderText(player, feedbackMsg) .. "\n\nSelecione uma opção abaixo:"

	local window = ModalWindow(AutoLoot.config.modals.main, "AutoLoot - Menu Principal", header)
	window:addChoice(1, string.format("AutoLoot: [%s]", formatFlag(AutoLoot.isEnabled(player))))
	window:addChoice(2, string.format("Coleta de Moedas: [%s]", formatFlag(AutoLoot.isGoldEnabled(player))))
	window:addChoice(3, string.format("Avisos no Chat: [%s]", formatFlag(AutoLoot.isMessagesEnabled(player))))
	window:addChoice(4, string.format("Efeito Visual no Corpo: [%s]", formatFlag(AutoLoot.isEffectEnabled(player))))
	window:addChoice(5, string.format("Minha Lista de Itens (%d/%d)", #items, maxSlots))
	window:addChoice(6, "Adicionar Item da Backpack")
	window:addChoice(7, "Adicionar por Categorias Populares")
	window:addChoice(8, "Limpar Toda a Lista")
	window:addChoice(9, "Ajuda e Comandos (!autoloot)")

	window:addButton(AutoLoot.config.buttons.primary, "Selecionar")
	window:addButton(AutoLoot.config.buttons.close, "Fechar")
	window:setDefaultEnterButton(AutoLoot.config.buttons.primary)
	window:setDefaultEscapeButton(AutoLoot.config.buttons.close)
	window:sendToPlayer(player)
	return true
end

function AutoLoot.openListWindow(player, feedbackMsg)
	local items = AutoLoot.getList(player)
	local maxSlots = AutoLoot.getMaxSlots(player)
	local lines = {}
	if feedbackMsg and feedbackMsg ~= "" then
		lines[#lines + 1] = ">> " .. feedbackMsg
		lines[#lines + 1] = ""
	end

	AutoLoot.sessionChoices[player:getId()] = {
		type = "list",
		items = items
	}

	if #items == 0 then
		lines[#lines + 1] = string.format("Sua lista está vazia (0/%d slots).", maxSlots)
		lines[#lines + 1] = "Use 'Voltar' para adicionar itens da backpack, por categorias ou use !autoloot add <nome/id>."
		local window = ModalWindow(AutoLoot.config.modals.list, "AutoLoot - Minha Lista", table.concat(lines, "\n"))
		window:addButton(AutoLoot.config.buttons.back, "Voltar")
		window:addButton(AutoLoot.config.buttons.close, "Fechar")
		window:setDefaultEnterButton(AutoLoot.config.buttons.back)
		window:setDefaultEscapeButton(AutoLoot.config.buttons.close)
		window:sendToPlayer(player)
		return true
	end

	lines[#lines + 1] = string.format("Itens na sua lista (%d/%d):", #items, maxSlots)
	lines[#lines + 1] = "Selecione um item e clique em 'Remover' para tirá-lo da lista."

	local window = ModalWindow(AutoLoot.config.modals.list, "AutoLoot - Minha Lista", table.concat(lines, "\n"))
	for i = 1, #items do
		local itemId = items[i]
		window:addChoice(i, string.format("%s (ID: %d)", getItemDisplayName(itemId), itemId))
	end

	window:addButton(AutoLoot.config.buttons.primary, "Remover")
	window:addButton(AutoLoot.config.buttons.secondary, "Limpar Tudo")
	window:addButton(AutoLoot.config.buttons.back, "Voltar")
	window:addButton(AutoLoot.config.buttons.close, "Fechar")
	window:setDefaultEnterButton(AutoLoot.config.buttons.primary)
	window:setDefaultEscapeButton(AutoLoot.config.buttons.close)
	window:sendToPlayer(player)
	return true
end

function AutoLoot.openBackpackWindow(player, feedbackMsg)
	local bpItems = AutoLoot.getBackpackLootableItems(player)
	local items = AutoLoot.getList(player)
	local maxSlots = AutoLoot.getMaxSlots(player)

	local lines = {}
	if feedbackMsg and feedbackMsg ~= "" then
		lines[#lines + 1] = ">> " .. feedbackMsg
		lines[#lines + 1] = ""
	end

	AutoLoot.sessionChoices[player:getId()] = {
		type = "backpack",
		items = bpItems
	}

	if #bpItems == 0 then
		lines[#lines + 1] = string.format("Slots em uso: %d/%d", #items, maxSlots)
		lines[#lines + 1] = "Nenhum item novo foi encontrado na sua backpack."
		lines[#lines + 1] = "Dica: coloque o item desejado na backpack ou use '!autoloot add <nome ou id>'."
		local window = ModalWindow(AutoLoot.config.modals.backpack, "AutoLoot - Adicionar da Backpack", table.concat(lines, "\n"))
		window:addButton(AutoLoot.config.buttons.back, "Voltar")
		window:addButton(AutoLoot.config.buttons.close, "Fechar")
		window:setDefaultEnterButton(AutoLoot.config.buttons.back)
		window:setDefaultEscapeButton(AutoLoot.config.buttons.close)
		window:sendToPlayer(player)
		return true
	end

	lines[#lines + 1] = string.format("Slots em uso: %d/%d", #items, maxSlots)
	lines[#lines + 1] = "Selecione um item da sua backpack para adicionar ao AutoLoot:"

	local window = ModalWindow(AutoLoot.config.modals.backpack, "AutoLoot - Adicionar da Backpack", table.concat(lines, "\n"))
	for i = 1, #bpItems do
		local entry = bpItems[i]
		window:addChoice(i, string.format("%s (ID: %d)", entry.name, entry.id))
	end

	window:addButton(AutoLoot.config.buttons.primary, "Adicionar")
	window:addButton(AutoLoot.config.buttons.back, "Voltar")
	window:addButton(AutoLoot.config.buttons.close, "Fechar")
	window:setDefaultEnterButton(AutoLoot.config.buttons.primary)
	window:setDefaultEscapeButton(AutoLoot.config.buttons.close)
	window:sendToPlayer(player)
	return true
end

function AutoLoot.openCategoriesWindow(player)
	local items = AutoLoot.getList(player)
	local maxSlots = AutoLoot.getMaxSlots(player)
	local msg = string.format("Slots em uso: %d/%d\nEscolha uma categoria para adicionar ou remover itens rapidamente:", #items, maxSlots)

	local window = ModalWindow(AutoLoot.config.modals.categories, "AutoLoot - Categorias", msg)
	for i = 1, #AutoLoot.categories do
		window:addChoice(i, AutoLoot.categories[i].name)
	end

	window:addButton(AutoLoot.config.buttons.primary, "Abrir")
	window:addButton(AutoLoot.config.buttons.back, "Voltar")
	window:addButton(AutoLoot.config.buttons.close, "Fechar")
	window:setDefaultEnterButton(AutoLoot.config.buttons.primary)
	window:setDefaultEscapeButton(AutoLoot.config.buttons.close)
	window:sendToPlayer(player)
	return true
end

function AutoLoot.openCategoryItemsWindow(player, categoryIndex, feedbackMsg)
	local category = AutoLoot.categories[categoryIndex]
	if not category then
		return AutoLoot.openCategoriesWindow(player)
	end

	local listSet = AutoLoot.getListSet(player)
	local items = AutoLoot.getList(player)
	local maxSlots = AutoLoot.getMaxSlots(player)

	local resolved = {}
	for i = 1, #category.items do
		local itemType = AutoLoot.resolveItemType(category.items[i])
		if itemType and AutoLoot.isLootableItemType(itemType) then
			resolved[#resolved + 1] = {
				id = itemType:getId(),
				name = itemType:getName()
			}
		end
	end

	AutoLoot.sessionChoices[player:getId()] = {
		type = "category",
		categoryIndex = categoryIndex,
		items = resolved
	}

	local lines = {}
	if feedbackMsg and feedbackMsg ~= "" then
		lines[#lines + 1] = ">> " .. feedbackMsg
		lines[#lines + 1] = ""
	end
	lines[#lines + 1] = string.format("Slots em uso: %d/%d", #items, maxSlots)
	lines[#lines + 1] = "Selecione um item para adicionar ou remover da sua lista:"

	local window = ModalWindow(AutoLoot.config.modals.categoryItems, "AutoLoot - " .. category.name, table.concat(lines, "\n"))
	for i = 1, #resolved do
		local entry = resolved[i]
		local tag = listSet[entry.id] and "[OK]" or "[  ]"
		window:addChoice(i, string.format("%s %s (ID: %d)", tag, entry.name, entry.id))
	end

	window:addButton(AutoLoot.config.buttons.primary, "Add/Remover")
	window:addButton(AutoLoot.config.buttons.secondary, "Add Todos")
	window:addButton(AutoLoot.config.buttons.back, "Voltar")
	window:addButton(AutoLoot.config.buttons.close, "Fechar")
	window:setDefaultEnterButton(AutoLoot.config.buttons.primary)
	window:setDefaultEscapeButton(AutoLoot.config.buttons.close)
	window:sendToPlayer(player)
	return true
end

function AutoLoot.openConfirmClearWindow(player)
	local items = AutoLoot.getList(player)
	if #items == 0 then
		return AutoLoot.openMainWindow(player, "Sua lista já está vazia.")
	end

	local msg = string.format(
		"Tem certeza que deseja remover TODOS os %d itens da sua lista de AutoLoot?\n\nEsta ação não pode ser desfeita.",
		#items
	)
	local window = ModalWindow(AutoLoot.config.modals.confirmClear, "AutoLoot - Confirmar Limpeza", msg)
	window:addButton(AutoLoot.config.buttons.primary, "Confirmar")
	window:addButton(AutoLoot.config.buttons.back, "Cancelar")
	window:setDefaultEscapeButton(AutoLoot.config.buttons.back)
	window:sendToPlayer(player)
	return true
end

function AutoLoot.openHelpWindow(player)
	local lines = {
		"Você pode usar o AutoLoot pela interface gráfica OU por comandos no chat:",
		"",
		"!autoloot (ou !autoloot menu) - Abre esta janela gráfica",
		"!autoloot on / off - Liga ou desliga o AutoLoot",
		"!autoloot add <nome ou id> - Adiciona qualquer item pelo nome em inglês ou ID",
		"!autoloot remove <nome ou id> - Remove um item da lista",
		"!autoloot list - Lista seus itens no chat",
		"!autoloot clear - Limpa todos os itens da lista",
		"!autoloot gold - Liga/desliga coleta de moedas",
		"!autoloot msg - Liga/desliga avisos no chat",
		"!autoloot effect - Liga/desliga efeito visual no corpo",
		"!autoloot help - Mostra a ajuda no chat"
	}

	local window = ModalWindow(AutoLoot.config.modals.help, "AutoLoot - Ajuda e Comandos", table.concat(lines, "\n"))
	window:addButton(AutoLoot.config.buttons.back, "Voltar")
	window:addButton(AutoLoot.config.buttons.close, "Fechar")
	window:setDefaultEnterButton(AutoLoot.config.buttons.back)
	window:setDefaultEscapeButton(AutoLoot.config.buttons.close)
	window:sendToPlayer(player)
	return true
end

function AutoLoot.handleModal(player, modalWindowId, buttonId, choiceId)
	local modals = AutoLoot.config.modals
	local btns = AutoLoot.config.buttons

	if modalWindowId ~= modals.main
		and modalWindowId ~= modals.list
		and modalWindowId ~= modals.backpack
		and modalWindowId ~= modals.categories
		and modalWindowId ~= modals.categoryItems
		and modalWindowId ~= modals.confirmClear
		and modalWindowId ~= modals.help then
		return false
	end

	if not player then
		return true
	end

	if SystemToggles and not SystemToggles.isEnabled("autoloot") then
		player:sendCancelMessage("O sistema de AutoLoot está temporariamente desativado pela administração.")
		return true
	end

	if buttonId == btns.close then
		AutoLoot.sessionChoices[player:getId()] = nil
		return true
	end

	if modalWindowId == modals.main then
		if buttonId ~= btns.primary then
			return true
		end

		if choiceId == 1 then
			local newState = not AutoLoot.isEnabled(player)
			AutoLoot.setEnabled(player, newState)
			AutoLoot.openMainWindow(player, "AutoLoot " .. formatFlag(newState) .. ".")
		elseif choiceId == 2 then
			local newState = not AutoLoot.isGoldEnabled(player)
			AutoLoot.setGoldEnabled(player, newState)
			AutoLoot.openMainWindow(player, "Coleta de moedas " .. formatFlag(newState) .. ".")
		elseif choiceId == 3 then
			local newState = not AutoLoot.isMessagesEnabled(player)
			AutoLoot.setMessagesEnabled(player, newState)
			AutoLoot.openMainWindow(player, "Avisos no chat " .. formatFlag(newState) .. ".")
		elseif choiceId == 4 then
			local newState = not AutoLoot.isEffectEnabled(player)
			AutoLoot.setEffectEnabled(player, newState)
			AutoLoot.openMainWindow(player, "Efeito visual " .. formatFlag(newState) .. ".")
		elseif choiceId == 5 then
			AutoLoot.openListWindow(player)
		elseif choiceId == 6 then
			AutoLoot.openBackpackWindow(player)
		elseif choiceId == 7 then
			AutoLoot.openCategoriesWindow(player)
		elseif choiceId == 8 then
			AutoLoot.openConfirmClearWindow(player)
		elseif choiceId == 9 then
			AutoLoot.openHelpWindow(player)
		end
		return true
	end

	if modalWindowId == modals.list then
		if buttonId == btns.back then
			AutoLoot.openMainWindow(player)
			return true
		end

		if buttonId == btns.secondary then
			AutoLoot.openConfirmClearWindow(player)
			return true
		end

		if buttonId == btns.primary then
			local session = AutoLoot.sessionChoices[player:getId()]
			local itemId = session and session.type == "list" and session.items and session.items[choiceId]
			if not itemId then
				AutoLoot.openListWindow(player, "Selecione um item válido.")
				return true
			end
			local _, msg = AutoLoot.removeItem(player, itemId)
			AutoLoot.openListWindow(player, msg)
		end
		return true
	end

	if modalWindowId == modals.backpack then
		if buttonId == btns.back then
			AutoLoot.openMainWindow(player)
			return true
		end

		if buttonId == btns.primary then
			local session = AutoLoot.sessionChoices[player:getId()]
			local entry = session and session.type == "backpack" and session.items and session.items[choiceId]
			if not entry then
				AutoLoot.openBackpackWindow(player, "Selecione um item válido.")
				return true
			end
			local _, msg = AutoLoot.addItem(player, entry.id)
			AutoLoot.openBackpackWindow(player, msg)
		end
		return true
	end

	if modalWindowId == modals.categories then
		if buttonId == btns.back then
			AutoLoot.openMainWindow(player)
			return true
		end

		if buttonId == btns.primary then
			AutoLoot.openCategoryItemsWindow(player, choiceId)
		end
		return true
	end

	if modalWindowId == modals.categoryItems then
		local session = AutoLoot.sessionChoices[player:getId()]
		local categoryIndex = session and session.type == "category" and session.categoryIndex or 1

		if buttonId == btns.back then
			AutoLoot.openCategoriesWindow(player)
			return true
		end

		if buttonId == btns.primary then
			local entry = session and session.items and session.items[choiceId]
			if not entry then
				AutoLoot.openCategoryItemsWindow(player, categoryIndex, "Selecione um item válido.")
				return true
			end
			local ok, msg
			if AutoLoot.findItemSlot(player, entry.id) then
				ok, msg = AutoLoot.removeItem(player, entry.id)
			else
				ok, msg = AutoLoot.addItem(player, entry.id)
			end
			AutoLoot.openCategoryItemsWindow(player, categoryIndex, msg)
			return true
		end

		if buttonId == btns.secondary then
			local entries = session and session.items or {}
			local added = 0
			local full = false
			for i = 1, #entries do
				if not AutoLoot.findItemSlot(player, entries[i].id) then
					local ok = AutoLoot.addItem(player, entries[i].id)
					if ok then
						added = added + 1
					else
						full = true
						break
					end
				end
			end
			local feedback
			if added > 0 and full then
				feedback = string.format("%d item(ns) adicionado(s). Sua lista atingiu o limite de slots.", added)
			elseif added > 0 then
				feedback = string.format("%d item(ns) adicionado(s) à sua lista.", added)
			elseif full then
				feedback = "Sua lista já está cheia."
			else
				feedback = "Todos os itens desta categoria já estão na sua lista."
			end
			AutoLoot.openCategoryItemsWindow(player, categoryIndex, feedback)
		end
		return true
	end

	if modalWindowId == modals.confirmClear then
		if buttonId == btns.primary then
			local removed = AutoLoot.clearList(player)
			AutoLoot.openMainWindow(player, string.format("Lista limpa (%d item(ns) removido(s)).", removed))
		else
			AutoLoot.openMainWindow(player)
		end
		return true
	end

	if modalWindowId == modals.help then
		if buttonId == btns.back then
			AutoLoot.openMainWindow(player)
		end
		return true
	end

	return true
end

local COIN_UPGRADES = {
	{ fromId = 2148, toId = 2152, rate = 100 }, -- 100 gold -> 1 platinum
	{ fromId = 2152, toId = 2160, rate = 100 }, -- 100 platinum -> 1 crystal
}

local function convertPlayerCoins(player)
	for i = 1, #COIN_UPGRADES do
		local rule = COIN_UPGRADES[i]
		local count = player:getItemCount(rule.fromId)
		local upgraded = math.floor(count / rule.rate)
		if upgraded > 0 then
			local toRemove = upgraded * rule.rate
			if player:removeItem(rule.fromId, toRemove) then
				player:addItem(rule.toId, upgraded)
			end
		end
	end
end

local function lootContainerRecursive(player, container, listSet, goldEnabled, summary)
	for i = container:getSize() - 1, 0, -1 do
		local item = container:getItem(i)
		if item then
			if item:isContainer() then
				lootContainerRecursive(player, item, listSet, goldEnabled, summary)
			end

			local itemId = item:getId()
			local coinValue = AutoLoot.config.coins[itemId]
			local count = item:getCount()

			if (goldEnabled and coinValue) or listSet[itemId] then
				local singular = item:getName()
				local plural = item:getPluralName()
				local itemWeight = item:getWeight()
				if player:getFreeCapacity() >= itemWeight and item:moveToSlot(player, CONST_SLOT_BACKPACK) then
					if not summary.entries[itemId] then
						summary.entries[itemId] = {
							count = 0,
							singular = singular,
							plural = plural
						}
						summary.order[#summary.order + 1] = itemId
					end
					summary.entries[itemId].count = summary.entries[itemId].count + count
					if coinValue then
						summary.lootedCoins = true
					end
				else
					summary.failedCount = summary.failedCount + 1
				end
			end
		end
	end
end

function AutoLoot.scanCorpse(playerId, pos, expectedCorpseId, monsterName)
	local player = Player(playerId)
	if not player then
		return
	end

	if not AutoLoot.isEnabled(player) then
		return
	end

	local tile = Tile(pos)
	if not tile then
		return
	end

	local tileItems = tile:getItems()
	if not tileItems then
		return
	end

	local corpse = nil
	for i = 1, #tileItems do
		local item = tileItems[i]
		if item and item:isContainer() then
			local corpseOwner = item:getAttribute(ITEM_ATTRIBUTE_CORPSEOWNER)
			local isOwner = (corpseOwner == playerId) or (corpseOwner == 0 and expectedCorpseId and expectedCorpseId > 0 and item:getId() == expectedCorpseId)
			local isCorpseMatch = (expectedCorpseId and expectedCorpseId > 0 and item:getId() == expectedCorpseId) or item:getType():isCorpse()
			if isOwner and isCorpseMatch then
				corpse = item
				break
			end
		end
	end

	if not corpse then
		return
	end

	local goldEnabled = AutoLoot.isGoldEnabled(player)
	local listSet = AutoLoot.getListSet(player)

	local summary = {
		entries = {},
		order = {},
		failedCount = 0,
		lootedCoins = false
	}

	lootContainerRecursive(player, corpse, listSet, goldEnabled, summary)

	if goldEnabled and summary.lootedCoins then
		convertPlayerCoins(player)
	end

	if #summary.order > 0 and AutoLoot.isEffectEnabled(player) then
		pos:sendMagicEffect(CONST_ME_MAGIC_GREEN)
	end

	if not AutoLoot.isMessagesEnabled(player) then
		return
	end

	if #summary.order > 0 then
		local formatted = {}
		for i = 1, #summary.order do
			local itemId = summary.order[i]
			local entry = summary.entries[itemId]
			local itemName = entry.count > 1 and entry.plural or entry.singular
			formatted[#formatted + 1] = string.format("%dx %s", entry.count, itemName)
		end

		player:sendTextMessage(
			MESSAGE_STATUS_DEFAULT,
			string.format("[AutoLoot] %s: %s.", monsterName or "Criatura", table.concat(formatted, ", "))
		)
	end

	if summary.failedCount > 0 then
		player:sendTextMessage(
			MESSAGE_STATUS_SMALL,
			"[AutoLoot] Backpack cheia ou sem capacidade livre para coletar parte do loot."
		)
	end
end
