AutoLoot = AutoLoot or {}

AutoLoot.config = {
	storages = {
		enabled = 78000,   -- -1 ou 1 = ativo, 0 = desativado
		gold = 78001,      -- 1 = coleta gold/platinum/crystal automaticamente
		bank = 78002,      -- 1 = deposita moedas coletadas direto no banco
		messages = 78003,  -- -1 ou 1 = mostra avisos no chat, 0 = silencioso
		slotStart = 78010  -- 78010 .. 78059 (ate 50 slots)
	},
	maxSlotsFree = 30,
	maxSlotsPremium = 50,
	scanDelayMs = 100,
	coins = {
		[2148] = 1,      -- gold coin
		[2152] = 100,    -- platinum coin
		[2160] = 10000   -- crystal coin
	}
}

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

function AutoLoot.isBankEnabled(player)
	return player:getStorageValue(AutoLoot.config.storages.bank) == 1
end

function AutoLoot.setBankEnabled(player, enabled)
	player:setStorageValue(AutoLoot.config.storages.bank, enabled and 1 or 0)
end

function AutoLoot.isMessagesEnabled(player)
	return player:getStorageValue(AutoLoot.config.storages.messages) ~= 0
end

function AutoLoot.setMessagesEnabled(player, enabled)
	player:setStorageValue(AutoLoot.config.storages.messages, enabled and 1 or 0)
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

	local cleaned = string.trim(query)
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
		return false, "Item não encontrado. Informe o nome exato em inglês ou o ID do item (ex: !autoloot add, dragon shield)."
	end

	local itemId = itemType:getId()
	if AutoLoot.config.coins[itemId] then
		return false, "Moedas não precisam ocupar espaço na lista! Use !autoloot gold para coletar gold, platinum e crystal automaticamente."
	end

	if not AutoLoot.isLootableItemType(itemType) then
		return false, string.format("O item '%s' (ID: %d) não pode ser adicionado ao AutoLoot.", itemType:getName(), itemId)
	end

	if AutoLoot.findItemSlot(player, itemId) then
		return false, string.format("O item '%s' (ID: %d) já está na sua lista de AutoLoot.", itemType:getName(), itemId)
	end

	local emptySlot = AutoLoot.findEmptySlot(player)
	if not emptySlot then
		return false, string.format("Sua lista está cheia (%d/%d itens). Remova algum item com !autoloot remove <item>.", AutoLoot.getMaxSlots(player), AutoLoot.getMaxSlots(player))
	end

	player:setStorageValue(emptySlot, itemId)
	return true, string.format("Item '%s' (ID: %d) adicionado ao AutoLoot.", itemType:getName(), itemId)
end

function AutoLoot.removeItem(player, query)
	local itemType = AutoLoot.resolveItemType(query)
	local itemId = itemType and itemType:getId() or tonumber(string.trim(query or ""))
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

local function lootContainerRecursive(player, container, listSet, goldEnabled, bankEnabled, summary)
	for i = container:getSize() - 1, 0, -1 do
		local item = container:getItem(i)
		if item then
			if item:isContainer() then
				lootContainerRecursive(player, item, listSet, goldEnabled, bankEnabled, summary)
			end

			local itemId = item:getId()
			local coinValue = AutoLoot.config.coins[itemId]
			local count = item:getCount()

			if goldEnabled and coinValue then
				if bankEnabled then
					local gp = coinValue * count
					if item:remove() then
						player:setBankBalance(player:getBankBalance() + gp)
						summary.bankGold = summary.bankGold + gp
					end
				else
					local itemWeight = item:getWeight()
					if player:getFreeCapacity() >= itemWeight and item:moveToSlot(player, CONST_SLOT_BACKPACK) then
						summary.items[#summary.items + 1] = string.format("%dx %s", count, count > 1 and item:getPluralName() or item:getName())
					else
						summary.failedCount = summary.failedCount + 1
					end
				end
			elseif listSet[itemId] then
				local itemName = count > 1 and item:getPluralName() or item:getName()
				local itemWeight = item:getWeight()
				if player:getFreeCapacity() >= itemWeight and item:moveToSlot(player, CONST_SLOT_BACKPACK) then
					summary.items[#summary.items + 1] = string.format("%dx %s", count, itemName)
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
	local bankEnabled = AutoLoot.isBankEnabled(player)
	local listSet = AutoLoot.getListSet(player)

	local summary = {
		items = {},
		bankGold = 0,
		failedCount = 0
	}

	lootContainerRecursive(player, corpse, listSet, goldEnabled, bankEnabled, summary)

	if not AutoLoot.isMessagesEnabled(player) then
		return
	end

	local parts = {}
	if #summary.items > 0 then
		parts[#parts + 1] = table.concat(summary.items, ", ")
	end
	if summary.bankGold > 0 then
		parts[#parts + 1] = string.format("+%d gp no banco", summary.bankGold)
	end

	if #parts > 0 then
		player:sendTextMessage(
			MESSAGE_STATUS_DEFAULT,
			string.format("[AutoLoot] %s: %s.", monsterName or "Criatura", table.concat(parts, " | "))
		)
	end

	if summary.failedCount > 0 then
		player:sendTextMessage(
			MESSAGE_STATUS_SMALL,
			"[AutoLoot] Backpack cheia ou sem capacidade livre para coletar parte do loot."
		)
	end
end
