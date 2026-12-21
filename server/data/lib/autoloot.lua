AutoLoot = AutoLoot or {}

AutoLoot.config = {
	storages = {
		enabled = 78000,   -- -1 ou 1 = ativo, 0 = desativado
		gold = 78001,      -- 1 = coleta gold/platinum/crystal automaticamente
		messages = 78003,  -- -1 ou 1 = mostra avisos no chat, 0 = silencioso
		effect = 78004,    -- -1 ou 1 = efeito visual no corpo ao coletar, 0 = desativado
		slotStart = 78010,  -- 78010 .. 78059 (ate 50 slots)
		limitStart = 78910  -- 78910 .. 78959 (limite por slot; <= 0 = sem limite)
	},
	opcode = 52,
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
		help = 7876,
		limitSelect = 7877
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
AutoLoot.clientUsers = AutoLoot.clientUsers or {}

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
	local seen = {}
	local maxSlots = AutoLoot.getMaxSlots(player)
	local startStorage = AutoLoot.config.storages.slotStart

	for i = 0, maxSlots - 1 do
		local itemId = player:getStorageValue(startStorage + i)
		if itemId > 0 and not seen[itemId] then
			seen[itemId] = true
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

function AutoLoot.getItemLimit(player, itemId)
	local slot = AutoLoot.findItemSlot(player, itemId)
	if not slot then
		return nil
	end
	local offset = slot - AutoLoot.config.storages.slotStart
	local limit = player:getStorageValue(AutoLoot.config.storages.limitStart + offset)
	if limit > 0 then
		return limit
	end
	return nil
end

function AutoLoot.getLimitsMap(player)
	local map = {}
	local maxSlots = AutoLoot.getMaxSlots(player)
	local slotStart = AutoLoot.config.storages.slotStart
	local limitStart = AutoLoot.config.storages.limitStart

	for i = 0, maxSlots - 1 do
		local itemId = player:getStorageValue(slotStart + i)
		if itemId > 0 then
			local limit = player:getStorageValue(limitStart + i)
			if limit > 0 then
				map[itemId] = limit
			end
		end
	end
	return map
end

function AutoLoot.setItemLimit(player, query, limitValue)
	local itemType = AutoLoot.resolveItemType(query)
	local itemId = itemType and itemType:getId() or tonumber(string.trim(tostring(query or "")))
	if not itemId or itemId <= 0 then
		return false, "Item não encontrado. Informe o nome ou ID do item."
	end

	if AutoLoot.config.coins[itemId] then
		return false, "Moedas não possuem opção de limite."
	end

	local slot = AutoLoot.findItemSlot(player, itemId)
	if not slot then
		local displayName = itemType and itemType:getName() or ("ID " .. itemId)
		return false, string.format("O item '%s' não está na sua lista de AutoLoot.", displayName)
	end

	local offset = slot - AutoLoot.config.storages.slotStart
	local limitStorage = AutoLoot.config.storages.limitStart + offset
	local displayName = itemType and itemType:getName() or ("ID " .. itemId)

	local num = tonumber(limitValue)
	if not num or num <= 0 then
		player:setStorageValue(limitStorage, -1)
		return true, string.format("Limite removido para '%s' (coleta ilimitada).", displayName)
	end

	num = math.floor(num)
	if num > 100000 then
		num = 100000
	end

	player:setStorageValue(limitStorage, num)
	return true, string.format("Limite de '%s' definido para %d unidade(s) no inventário.", displayName, num)
end

function AutoLoot.findItemSlot(player, itemId, includeAllSlots)
	local maxSlots = includeAllSlots and AutoLoot.config.maxSlotsPremium or AutoLoot.getMaxSlots(player)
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

	local offset = emptySlot - AutoLoot.config.storages.slotStart
	player:setStorageValue(emptySlot, itemId)
	player:setStorageValue(AutoLoot.config.storages.limitStart + offset, -1)
	return true, string.format("Item '%s' (ID: %d) adicionado ao AutoLoot.", itemType:getName(), itemId)
end

function AutoLoot.removeItem(player, query)
	local itemType = AutoLoot.resolveItemType(query)
	local itemId = itemType and itemType:getId() or tonumber(string.trim(tostring(query or "")))
	if not itemId or itemId <= 0 then
		return false, "Item não encontrado. Informe o nome ou ID do item que deseja remover."
	end

	local startStorage = AutoLoot.config.storages.slotStart
	local limitStart = AutoLoot.config.storages.limitStart
	local removedCount = 0
	for i = 0, AutoLoot.config.maxSlotsPremium - 1 do
		if player:getStorageValue(startStorage + i) == itemId then
			player:setStorageValue(startStorage + i, -1)
			player:setStorageValue(limitStart + i, -1)
			removedCount = removedCount + 1
		end
	end

	if removedCount == 0 then
		local displayName = itemType and itemType:getName() or tostring(itemId)
		return false, string.format("O item '%s' não está na sua lista de AutoLoot.", displayName)
	end

	local displayName = itemType and itemType:getName() or ("ID " .. itemId)
	return true, string.format("Item '%s' (ID: %d) removido da sua lista de AutoLoot.", displayName, itemId)
end

function AutoLoot.clearList(player)
	local removed = 0
	local startStorage = AutoLoot.config.storages.slotStart

	local limitStart = AutoLoot.config.storages.limitStart
	for i = 0, AutoLoot.config.maxSlotsPremium - 1 do
		local storageKey = startStorage + i
		if player:getStorageValue(storageKey) > 0 then
			player:setStorageValue(storageKey, -1)
			removed = removed + 1
		end
		player:setStorageValue(limitStart + i, -1)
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
	lines[#lines + 1] = "Selecione um item para remover ou definir limite máximo no inventário."

	local limitsMap = AutoLoot.getLimitsMap(player)
	local window = ModalWindow(AutoLoot.config.modals.list, "AutoLoot - Minha Lista", table.concat(lines, "\n"))
	for i = 1, #items do
		local itemId = items[i]
		local limit = limitsMap[itemId]
		local limitText = limit and ("Máx: " .. limit) or "Sem limite"
		window:addChoice(i, string.format("%s [%s]", getItemDisplayName(itemId), limitText))
	end

	window:addButton(AutoLoot.config.buttons.secondary, "Limite")
	window:addButton(AutoLoot.config.buttons.primary, "Remover")
	window:addButton(AutoLoot.config.buttons.back, "Voltar")
	window:addButton(AutoLoot.config.buttons.close, "Fechar")
	window:setDefaultEnterButton(AutoLoot.config.buttons.secondary)
	window:setDefaultEscapeButton(AutoLoot.config.buttons.close)
	window:sendToPlayer(player)
	return true
end

local LIMIT_PRESETS = { 0, 5, 10, 20, 50, 100, 200, 500, 1000 }

function AutoLoot.openLimitSelectWindow(player, itemId, feedbackMsg)
	local currentLimit = AutoLoot.getItemLimit(player, itemId)
	local limitLabel = currentLimit and tostring(currentLimit) or "Sem limite"
	local lines = {}
	if feedbackMsg and feedbackMsg ~= "" then
		lines[#lines + 1] = ">> " .. feedbackMsg
		lines[#lines + 1] = ""
	end
	lines[#lines + 1] = string.format("Item: %s (ID: %d)", getItemDisplayName(itemId), itemId)
	lines[#lines + 1] = string.format("Limite atual: %s | Na bag: %d", limitLabel, player:getItemCount(itemId))
	lines[#lines + 1] = "Escolha o limite máximo no inventário (ou use '!autoloot limit <item>, <qtd>'):"

	AutoLoot.sessionChoices[player:getId()] = {
		type = "limitSelect",
		itemId = itemId,
		presets = LIMIT_PRESETS
	}

	local window = ModalWindow(AutoLoot.config.modals.limitSelect, "AutoLoot - Limite do Item", table.concat(lines, "\n"))
	for i = 1, #LIMIT_PRESETS do
		local val = LIMIT_PRESETS[i]
		if val == 0 then
			window:addChoice(i, "Sem limite (coleta ilimitada)")
		else
			window:addChoice(i, string.format("Máximo de %d unidade(s)", val))
		end
	end

	window:addButton(AutoLoot.config.buttons.primary, "Aplicar")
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
		and modalWindowId ~= modals.help
		and modalWindowId ~= modals.limitSelect then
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
			local session = AutoLoot.sessionChoices[player:getId()]
			local itemId = session and session.type == "list" and session.items and session.items[choiceId]
			if itemId then
				AutoLoot.openLimitSelectWindow(player, itemId)
			else
				AutoLoot.openListWindow(player, "Selecione um item válido.")
			end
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

	if modalWindowId == modals.limitSelect then
		if buttonId == btns.back then
			AutoLoot.openListWindow(player)
			return true
		end
		if buttonId == btns.primary then
			local session = AutoLoot.sessionChoices[player:getId()]
			local itemId = session and session.type == "limitSelect" and session.itemId
			local presets = session and session.presets or {}
			local val = presets[choiceId]
			if itemId and val ~= nil then
				local _, msg = AutoLoot.setItemLimit(player, itemId, val)
				AutoLoot.openListWindow(player, msg)
			else
				AutoLoot.openListWindow(player)
			end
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

local function collectPlayerContainersBFS(player)
	local containers = {}
	local mainBp = player:getSlotItem(CONST_SLOT_BACKPACK)
	if not mainBp or not mainBp:isContainer() then
		return containers
	end

	local visited = {}
	local queue = { mainBp }
	local head = 1
	while head <= #queue do
		local cur = queue[head]
		head = head + 1
		if cur and cur:isContainer() then
			local uid = cur:getUniqueId()
			local cid = cur:getId()
			if not visited[uid] and cid ~= ITEM_STORE_INBOX and cid ~= GOLD_POUNCH and cur:getCapacity() > 0 then
				visited[uid] = true
				containers[#containers + 1] = cur
				local sz = cur:getSize()
				for i = 0, sz - 1 do
					local sub = cur:getItem(i)
					if sub and sub:isContainer() then
						queue[#queue + 1] = sub
					end
				end
			end
		end
	end
	return containers
end

local function computeAffordableCount(player, itemType, wantCount)
	local unitWeight = itemType:getWeight(1)
	if unitWeight <= 0 then
		return wantCount
	end
	local freeCap = player:getFreeCapacity()
	local maxByCap = math.min(wantCount, math.floor(freeCap / unitWeight))
	while maxByCap > 0 and freeCap < itemType:getWeight(maxByCap) do
		maxByCap = maxByCap - 1
	end
	return math.max(0, maxByCap)
end

local function isSourceAvailable(sourceItem, expectedParent, sourceState)
	if not sourceItem then
		return true
	end
	if sourceState and sourceState.depleted then
		return false
	end
	local parent = sourceItem:getParent()
	if not parent then
		return false
	end
	if expectedParent and parent ~= expectedParent then
		return false
	end
	return true
end

local function transferStackUnits(container, itemId, qty, sourceItem, expectedParent, sourceState)
	if sourceItem and isSourceAvailable(sourceItem, expectedParent, sourceState) and qty == sourceItem:getCount() then
		if sourceItem:moveTo(container, 0) then
			if sourceState then sourceState.depleted = true end
			return true
		end
		return false
	end
	local added = container:addItem(itemId, qty, INDEX_WHEREEVER, 0)
	if not added then
		return false
	end
	if sourceItem and isSourceAvailable(sourceItem, expectedParent, sourceState) then
		local curCount = sourceItem:getCount()
		sourceItem:remove(qty)
		if qty >= curCount and sourceState then
			sourceState.depleted = true
		end
	end
	return true
end

local function fillStackableIntoContainers(player, itemId, wantCount, containers, sourceItem)
	local itemType = ItemType(itemId)
	if not itemType or itemType:getId() == 0 or not itemType:isStackable() then
		return 0
	end

	local remaining = computeAffordableCount(player, itemType, wantCount)
	if remaining <= 0 then
		return 0
	end

	local expectedParent = sourceItem and sourceItem:getParent() or nil
	local sourceState = { depleted = false }
	local movedTotal = 0

	-- 1) Prioriza completar stacks incompletos (< 100) na backpack e em todas as sub-bags
	for ci = 1, #containers do
		if remaining <= 0 or not isSourceAvailable(sourceItem, expectedParent, sourceState) then break end
		local c = containers[ci]
		local sz = c:getSize()
		for idx = 0, sz - 1 do
			if remaining <= 0 or not isSourceAvailable(sourceItem, expectedParent, sourceState) then break end
			local existing = c:getItem(idx)
			if existing and existing:getId() == itemId and existing:getCount() < 100 then
				local space = 100 - existing:getCount()
				local take = math.min(remaining, space)
				if take > 0 and player:getFreeCapacity() >= itemType:getWeight(take) then
					if transferStackUnits(c, itemId, take, sourceItem, expectedParent, sourceState) then
						movedTotal = movedTotal + take
						remaining = remaining - take
					end
				end
			end
		end
	end

	-- 2) Se ainda restar quantidade, busca slots vazios na backpack e em sub-bags recursivamente
	for ci = 1, #containers do
		if remaining <= 0 or not isSourceAvailable(sourceItem, expectedParent, sourceState) then break end
		local c = containers[ci]
		while remaining > 0 and isSourceAvailable(sourceItem, expectedParent, sourceState) and c:getSize() < c:getCapacity() do
			local put = math.min(remaining, 100)
			if player:getFreeCapacity() < itemType:getWeight(put) then
				remaining = 0
				break
			end
			if transferStackUnits(c, itemId, put, sourceItem, expectedParent, sourceState) then
				movedTotal = movedTotal + put
				remaining = remaining - put
			else
				break
			end
		end
	end

	return movedTotal
end

local function lootCorpseItemRecursive(player, corpseItem, maxTake)
	if not player or not corpseItem or not corpseItem:getParent() then
		return 0, true
	end

	local containers = collectPlayerContainersBFS(player)
	if #containers == 0 then
		return 0, true
	end

	local itemId = corpseItem:getId()
	local itemType = ItemType(itemId)
	local count = corpseItem:getCount()
	local wantTake = math.min(count, maxTake or count)
	if wantTake <= 0 then
		return 0, false
	end

	if not itemType:isStackable() then
		if player:getFreeCapacity() < corpseItem:getWeight() then
			return 0, true
		end
		for ci = 1, #containers do
			local c = containers[ci]
			if c ~= corpseItem and c:getSize() < c:getCapacity() then
				if corpseItem:moveTo(c, 0) then
					return count, false
				end
			end
		end
		return 0, true
	end

	local movedTotal = fillStackableIntoContainers(player, itemId, wantTake, containers, corpseItem)
	return movedTotal, (movedTotal < wantTake)
end

local function convertPlayerCoins(player)
	for i = 1, #COIN_UPGRADES do
		local rule = COIN_UPGRADES[i]
		local count = player:getItemCount(rule.fromId)
		local upgraded = math.floor(count / rule.rate)
		if upgraded > 0 then
			local toRemove = upgraded * rule.rate
			if player:removeItem(rule.fromId, toRemove) then
				local containers = collectPlayerContainersBFS(player)
				local added = fillStackableIntoContainers(player, rule.toId, upgraded, containers, nil)
				if added < upgraded then
					player:addItem(rule.toId, upgraded - added, false)
				end
			end
		end
	end
end

local function recordLootSummary(summary, itemId, count, singular, plural, isCoin)
	if not summary.entries[itemId] then
		summary.entries[itemId] = {
			count = 0,
			singular = singular,
			plural = plural
		}
		summary.order[#summary.order + 1] = itemId
	end
	summary.entries[itemId].count = summary.entries[itemId].count + count
	if isCoin then
		summary.lootedCoins = true
	end
end

local function lootContainerRecursive(player, container, listSet, limitsMap, goldEnabled, summary)
	for i = container:getSize() - 1, 0, -1 do
		local item = container:getItem(i)
		if item then
			if item:isContainer() then
				lootContainerRecursive(player, item, listSet, limitsMap, goldEnabled, summary)
			end

			local itemId = item:getId()
			local coinValue = AutoLoot.config.coins[itemId]
			local count = item:getCount()

			if (goldEnabled and coinValue) or listSet[itemId] then
				local singular = item:getName()
				local plural = item:getPluralName()
				local limit = (not coinValue) and limitsMap[itemId] or nil

				if limit and limit > 0 then
					local currentCount = player:getItemCount(itemId)
					local canTake = limit - currentCount
					if canTake <= 0 then
						summary.limitReached = true
					else
						local moved, hadPartialFail = lootCorpseItemRecursive(player, item, canTake)
						if moved > 0 then
							recordLootSummary(summary, itemId, moved, singular, plural, false)
						end
						if hadPartialFail then
							summary.failedCount = summary.failedCount + 1
						end
					end
				else
					local moved, hadPartialFail = lootCorpseItemRecursive(player, item, count)
					if moved > 0 then
						recordLootSummary(summary, itemId, moved, singular, plural, coinValue ~= nil)
					end
					if hadPartialFail then
						summary.failedCount = summary.failedCount + 1
					end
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
	local limitsMap = AutoLoot.getLimitsMap(player)

	local summary = {
		entries = {},
		order = {},
		failedCount = 0,
		lootedCoins = false,
		limitReached = false
	}

	lootContainerRecursive(player, corpse, listSet, limitsMap, goldEnabled, summary)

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


-- =========================================================================
-- ExtendedOpcode (OTClientV8 / WebClient) - Interface Rica com Chunking
-- =========================================================================

AutoLoot.chunkSeq = AutoLoot.chunkSeq or 0
local OPCODE_CHUNK_SIZE = 3800

local LATIN1_TO_ASCII = {
	[192] = "A", [193] = "A", [194] = "A", [195] = "A", [196] = "A", [197] = "A",
	[199] = "C", [200] = "E", [201] = "E", [202] = "E", [203] = "E",
	[204] = "I", [205] = "I", [206] = "I", [207] = "I",
	[209] = "N", [210] = "O", [211] = "O", [212] = "O", [213] = "O", [214] = "O",
	[217] = "U", [218] = "U", [219] = "U", [220] = "U", [221] = "Y",
	[224] = "a", [225] = "a", [226] = "a", [227] = "a", [228] = "a", [229] = "a",
	[231] = "c", [232] = "e", [233] = "e", [234] = "e", [235] = "e",
	[236] = "i", [237] = "i", [238] = "i", [239] = "i",
	[241] = "n", [242] = "o", [243] = "o", [244] = "o", [245] = "o", [246] = "o",
	[249] = "u", [250] = "u", [251] = "u", [252] = "u", [253] = "y", [255] = "y"
}

local function toAsciiSafe(str)
	str = tostring(str or "")
	return (str:gsub("[\128-\255]", function(ch)
		return LATIN1_TO_ASCII[ch:byte()] or ""
	end))
end

local function jsonEscape(str)
	str = toAsciiSafe(str)
	str = str:gsub("\\", "\\\\")
	str = str:gsub('"', '\\"')
	str = str:gsub("\n", "\\n")
	str = str:gsub("\r", "\\r")
	str = str:gsub("\t", "\\t")
	str = str:gsub("[%z\1-\31]", "")
	return '"' .. str .. '"'
end

local function jsonEncodeValue(val)
	local t = type(val)
	if t == "nil" then
		return "null"
	elseif t == "boolean" then
		return val and "true" or "false"
	elseif t == "number" then
		if val ~= val or val == math.huge or val == -math.huge then
			return "0"
		end
		return tostring(val)
	elseif t == "string" then
		return jsonEscape(val)
	elseif t == "table" then
		local isArray = true
		local maxIdx = 0
		for k, _ in pairs(val) do
			if type(k) ~= "number" or k < 1 or math.floor(k) ~= k then
				isArray = false
				break
			end
			if k > maxIdx then maxIdx = k end
		end
		if isArray and maxIdx == #val then
			local parts = {}
			for i = 1, #val do
				parts[i] = jsonEncodeValue(val[i])
			end
			return "[" .. table.concat(parts, ",") .. "]"
		else
			local parts = {}
			for k, v in pairs(val) do
				parts[#parts + 1] = jsonEscape(tostring(k)) .. ":" .. jsonEncodeValue(v)
			end
			return "{" .. table.concat(parts, ",") .. "}"
		end
	end
	return "null"
end

local function jsonDecodeFlatObject(str)
	local obj = {}
	if type(str) ~= "string" then
		return obj
	end
	for k, v in str:gmatch('"([^"]+)"%s*:%s*"([^"]*)"') do
		obj[k] = v
	end
	for k, v in str:gmatch('"([^"]+)"%s*:%s*(-?%d+%.?%d*)') do
		if obj[k] == nil then
			obj[k] = tonumber(v)
		end
	end
	for k in str:gmatch('"([^"]+)"%s*:%s*true') do
		obj[k] = true
	end
	for k in str:gmatch('"([^"]+)"%s*:%s*false') do
		obj[k] = false
	end
	return obj
end

local function getClientIdSafe(itemId)
	local it = ItemType(itemId)
	if it and it:getId() > 0 then
		local cid = it:getClientId()
		if cid and cid > 0 then
			return cid
		end
	end
	return itemId
end

local function sendChunkedOpcode(player, payload)
	if not player or not player.sendExtendedOpcode then
		return false
	end
	if #payload <= OPCODE_CHUNK_SIZE then
		return player:sendExtendedOpcode(AutoLoot.config.opcode, payload)
	end

	AutoLoot.chunkSeq = (AutoLoot.chunkSeq % 1000000) + 1
	local seq = AutoLoot.chunkSeq
	local total = math.ceil(#payload / OPCODE_CHUNK_SIZE)
	for idx = 1, total do
		local s = (idx - 1) * OPCODE_CHUNK_SIZE + 1
		local e = math.min(idx * OPCODE_CHUNK_SIZE, #payload)
		local frame = string.format("C|%d|%d|%d|%s", seq, idx, total, payload:sub(s, e))
		if not player:sendExtendedOpcode(AutoLoot.config.opcode, frame) then
			return false
		end
	end
	return true
end

function AutoLoot.buildClientState(player, feedbackMsg, okFlag)
	local items = AutoLoot.getList(player)
	local limitsMap = AutoLoot.getLimitsMap(player)

	local itemEntries = {}
	for i = 1, #items do
		local itemId = items[i]
		itemEntries[#itemEntries + 1] = {
			id = itemId,
			clientId = getClientIdSafe(itemId),
			name = getItemDisplayName(itemId),
			limit = limitsMap[itemId] or 0,
			count = player:getItemCount(itemId)
		}
	end

	return {
		action = "state",
		ok = okFlag ~= false,
		feedback = feedbackMsg or "",
		enabled = AutoLoot.isEnabled(player),
		gold = AutoLoot.isGoldEnabled(player),
		messages = AutoLoot.isMessagesEnabled(player),
		effect = AutoLoot.isEffectEnabled(player),
		slots = #items,
		maxSlots = AutoLoot.getMaxSlots(player),
		isPremium = player:isPremium(),
		items = itemEntries
	}
end

function AutoLoot.buildBackpackPayload(player)
	local bpRaw = AutoLoot.getBackpackLootableItems(player)
	local bpEntries = {}
	for i = 1, #bpRaw do
		local entry = bpRaw[i]
		bpEntries[#bpEntries + 1] = {
			id = entry.id,
			clientId = getClientIdSafe(entry.id),
			name = entry.name
		}
	end
	return {
		action = "backpack",
		backpack = bpEntries
	}
end

function AutoLoot.buildCategoriesPayload()
	local catEntries = {}
	for c = 1, #AutoLoot.categories do
		local cat = AutoLoot.categories[c]
		local catItems = {}
		for j = 1, #cat.items do
			local it = AutoLoot.resolveItemType(cat.items[j])
			if it then
				local id = it:getId()
				catItems[#catItems + 1] = {
					id = id,
					clientId = getClientIdSafe(id),
					name = it:getName()
				}
			end
		end
		catEntries[#catEntries + 1] = {
			index = c,
			name = cat.name,
			items = catItems
		}
	end
	return {
		action = "categories",
		categories = catEntries
	}
end

function AutoLoot.sendClientState(player, feedbackMsg, okFlag)
	if not player or not player.sendExtendedOpcode then
		return false
	end
	local payload = jsonEncodeValue(AutoLoot.buildClientState(player, feedbackMsg, okFlag))
	return sendChunkedOpcode(player, payload)
end

function AutoLoot.sendBackpackState(player)
	if not player or not player.sendExtendedOpcode then
		return false
	end
	local payload = jsonEncodeValue(AutoLoot.buildBackpackPayload(player))
	return sendChunkedOpcode(player, payload)
end

function AutoLoot.getSearchCatalog()
	if AutoLoot.searchCatalog then
		return AutoLoot.searchCatalog
	end
	local catalog = {}
	for id = 100, 35000 do
		local it = ItemType(id)
		if it and it:getId() > 0 and AutoLoot.isLootableItemType(it) then
			local name = it:getName()
			if name and name ~= "" then
				catalog[#catalog + 1] = {
					id = id,
					clientId = getClientIdSafe(id),
					name = name,
					lowerName = name:lower()
				}
			end
		end
	end
	AutoLoot.searchCatalog = catalog
	return catalog
end

function AutoLoot.searchItems(query, maxResults)
	local cleaned = string.trim(tostring(query or ""))
	if cleaned == "" then
		return {}
	end
	local limit = maxResults or 40
	local results = {}
	local seen = {}

	local numericId = tonumber(cleaned)
	if numericId then
		local it = ItemType(math.floor(numericId))
		if it and it:getId() > 0 and AutoLoot.isLootableItemType(it) then
			local name = it:getName()
			if name and name ~= "" then
				results[#results + 1] = {
					id = it:getId(),
					clientId = getClientIdSafe(it:getId()),
					name = name
				}
			end
		end
		return results
	end

	local qLower = cleaned:lower()
	local exact = ItemType(cleaned)
	if exact and exact:getId() > 0 and AutoLoot.isLootableItemType(exact) then
		local exactName = exact:getName()
		if exactName and exactName ~= "" then
			local eid = exact:getId()
			seen[eid] = true
			results[#results + 1] = {
				id = eid,
				clientId = getClientIdSafe(eid),
				name = exactName
			}
		end
	end

	local catalog = AutoLoot.getSearchCatalog()
	for i = 1, #catalog do
		local entry = catalog[i]
		if not seen[entry.id] and entry.lowerName:find(qLower, 1, true) then
			seen[entry.id] = true
			results[#results + 1] = {
				id = entry.id,
				clientId = entry.clientId,
				name = entry.name
			}
			if #results >= limit then
				break
			end
		end
	end
	return results
end

function AutoLoot.sendSearchState(player, query)
	if not player or not player.sendExtendedOpcode then
		return false
	end
	local payload = jsonEncodeValue({
		action = "search",
		query = tostring(query or ""),
		results = AutoLoot.searchItems(query, 40)
	})
	return sendChunkedOpcode(player, payload)
end

function AutoLoot.sendCategoriesState(player)
	if not player or not player.sendExtendedOpcode then
		return false
	end
	local payload = jsonEncodeValue(AutoLoot.buildCategoriesPayload())
	return sendChunkedOpcode(player, payload)
end

function AutoLoot.syncClientIfActive(player, feedbackMsg, okFlag)
	if player and AutoLoot.clientUsers[player:getId()] and player.sendExtendedOpcode then
		AutoLoot.sendClientState(player, feedbackMsg, okFlag)
	end
end

function AutoLoot.openUI(player)
	if not player then
		return false
	end
	if AutoLoot.clientUsers[player:getId()] and player.sendExtendedOpcode then
		local payload = jsonEncodeValue({
			action = "open",
			state = AutoLoot.buildClientState(player, "", true)
		})
		return sendChunkedOpcode(player, payload)
	end
	return AutoLoot.openMainWindow(player)
end

function AutoLoot.handleExtendedOpcode(player, opcode, buffer)
	if opcode ~= AutoLoot.config.opcode then
		return false
	end

	AutoLoot.clientUsers[player:getId()] = true
	local req = jsonDecodeFlatObject(buffer)
	local action = tostring(req.action or "")

	if action == "hello" then
		return true
	end

	if SystemToggles and not SystemToggles.isEnabled("autoloot") then
		AutoLoot.sendClientState(player, "O sistema de AutoLoot esta temporariamente desativado pela administracao.", false)
		return true
	end

	if action == "open" or action == "refresh" then
		AutoLoot.sendClientState(player, "", true)
		return true
	end

	if action == "getBackpack" then
		AutoLoot.sendBackpackState(player)
		return true
	end

	if action == "getCategories" then
		AutoLoot.sendCategoriesState(player)
		return true
	end

	if action == "search" then
		AutoLoot.sendSearchState(player, req.query)
		return true
	end

	if action == "toggle" then
		local target = tostring(req.target or "")
		local msg = ""
		if target == "enabled" then
			local v = not AutoLoot.isEnabled(player)
			AutoLoot.setEnabled(player, v)
			msg = "AutoLoot " .. formatFlag(v) .. "."
		elseif target == "gold" then
			local v = not AutoLoot.isGoldEnabled(player)
			AutoLoot.setGoldEnabled(player, v)
			msg = "Coleta de moedas " .. formatFlag(v) .. "."
		elseif target == "messages" then
			local v = not AutoLoot.isMessagesEnabled(player)
			AutoLoot.setMessagesEnabled(player, v)
			msg = "Avisos no chat " .. formatFlag(v) .. "."
		elseif target == "effect" then
			local v = not AutoLoot.isEffectEnabled(player)
			AutoLoot.setEffectEnabled(player, v)
			msg = "Efeito visual " .. formatFlag(v) .. "."
		end
		AutoLoot.sendClientState(player, msg, true)
		return true
	end

	if action == "add" then
		local query = req.itemId
		if req.clientId and tonumber(req.clientId) then
			local it = Game.getItemIdByClientId(tonumber(req.clientId))
			if it and it:getId() > 0 then
				query = it:getId()
			end
		elseif req.query and req.query ~= "" then
			query = req.query
		end
		local ok, msg = AutoLoot.addItem(player, query)
		AutoLoot.sendClientState(player, msg, ok)
		return true
	end

	if action == "remove" then
		local ok, msg = AutoLoot.removeItem(player, req.itemId)
		AutoLoot.sendClientState(player, msg, ok)
		return true
	end

	if action == "setLimit" then
		local ok, msg = AutoLoot.setItemLimit(player, req.itemId, req.limit)
		AutoLoot.sendClientState(player, msg, ok)
		return true
	end

	if action == "clear" then
		local removed = AutoLoot.clearList(player)
		AutoLoot.sendClientState(player, string.format("Lista limpa (%d item(ns) removido(s)).", removed), true)
		return true
	end

	if action == "addCategory" then
		local catIdx = tonumber(req.categoryIndex) or 0
		local cat = AutoLoot.categories[catIdx]
		if not cat then
			AutoLoot.sendClientState(player, "Categoria inválida.", false)
			return true
		end
		local added = 0
		local full = false
		for i = 1, #cat.items do
			local it = AutoLoot.resolveItemType(cat.items[i])
			if it and not AutoLoot.findItemSlot(player, it:getId()) then
				local ok = AutoLoot.addItem(player, it:getId())
				if ok then
					added = added + 1
				else
					full = true
					break
				end
			end
		end
		local msg = added > 0 and string.format("%d item(ns) adicionado(s).", added) or (full and "Sua lista está cheia." or "Todos os itens já estão na lista.")
		AutoLoot.sendClientState(player, msg, not full or added > 0)
		return true
	end

	return true
end
