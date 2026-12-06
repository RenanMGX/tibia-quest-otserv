ForgeSystem = ForgeSystem or {}

ForgeSystem.config = {
	modalId = 7840,
	maxTier = 5,
	fatalChancePerTier = 2.0,    -- 2% por tier na arma (ate 10% no +5) -> +50% dano
	fatalDamageMultiplier = 1.5,
	dodgeChancePerTier = 1.5,    -- 1.5% por tier em armadura/escudo
	maxTotalDodgeChance = 25.0,  -- teto global de esquiva para manter equilibrio
	fusionChanceBonus = 20,      -- +20% de chance na fusao de item igual
	buttons = {
		upgradeGold = 1,
		upgradeFusion = 2,
		close = 3
	},
	tiers = {
		[1] = { goldCost = 50000,   fusionGold = 25000,   chance = 80 },
		[2] = { goldCost = 150000,  fusionGold = 75000,   chance = 65 },
		[3] = { goldCost = 400000,  fusionGold = 200000,  chance = 50 },
		[4] = { goldCost = 1000000, fusionGold = 500000,  chance = 35 },
		[5] = { goldCost = 2500000, fusionGold = 1250000, chance = 20 }
	},
	slots = {
		{ slot = CONST_SLOT_LEFT,  label = "Mão Esquerda" },
		{ slot = CONST_SLOT_RIGHT, label = "Mão Direita" },
		{ slot = CONST_SLOT_HEAD,  label = "Elmo" },
		{ slot = CONST_SLOT_ARMOR, label = "Armadura" },
		{ slot = CONST_SLOT_LEGS,  label = "Calça" },
		{ slot = CONST_SLOT_FEET,  label = "Botas" }
	}
}

ForgeSystem.viewerSlots = ForgeSystem.viewerSlots or {}

function ForgeSystem.isEnabled()
	return not SystemToggles or SystemToggles.isEnabled("forge_system")
end

function ForgeSystem.getItemTier(item)
	if not item then
		return 0
	end
	local desc = item:getAttribute(ITEM_ATTRIBUTE_DESCRIPTION) or ""
	local tierStr = desc:match("%[Forge Tier %+(%d+)")
	return tonumber(tierStr) or 0
end

function ForgeSystem.classifyItem(item)
	if not item then
		return nil
	end
	local itemType = item:getType()
	if not itemType or itemType:getId() == 0 then
		return nil
	end
	if itemType:isStackable() or itemType:isContainer() then
		return nil
	end

	local baseAtk = itemType:getAttack()
	local baseArm = itemType:getArmor()
	local baseDef = itemType:getDefense()

	if baseAtk and baseAtk > 0 then
		return "weapon", baseAtk
	elseif baseArm and baseArm > 0 then
		return "armor", baseArm
	elseif baseDef and baseDef > 0 then
		return "shield", baseDef
	end
	return nil
end

function ForgeSystem.applyTierToItem(item, newTier)
	local kind, baseStat = ForgeSystem.classifyItem(item)
	if not kind then
		return false
	end

	local itemType = item:getType()
	local baseName = itemType:getName()
	item:setAttribute(ITEM_ATTRIBUTE_NAME, string.format("%s [+%d]", baseName, newTier))

	local tag
	if kind == "weapon" then
		item:setAttribute(ITEM_ATTRIBUTE_ATTACK, baseStat + newTier)
		local fatalPct = newTier * ForgeSystem.config.fatalChancePerTier
		tag = string.format("[Forge Tier +%d | +%d Atk | Fatal: %.1f%%]", newTier, newTier, fatalPct)
	elseif kind == "armor" then
		item:setAttribute(ITEM_ATTRIBUTE_ARMOR, baseStat + newTier)
		local dodgePct = newTier * ForgeSystem.config.dodgeChancePerTier
		tag = string.format("[Forge Tier +%d | +%d Arm | Ruse/Dodge: %.1f%%]", newTier, newTier, dodgePct)
	else
		item:setAttribute(ITEM_ATTRIBUTE_DEFENSE, baseStat + newTier)
		local dodgePct = newTier * ForgeSystem.config.dodgeChancePerTier
		tag = string.format("[Forge Tier +%d | +%d Def | Ruse/Dodge: %.1f%%]", newTier, newTier, dodgePct)
	end

	item:setAttribute(ITEM_ATTRIBUTE_DESCRIPTION, tag)
	return true
end

local function findDuplicateInContainer(container, targetId)
	for i = container:getSize() - 1, 0, -1 do
		local item = container:getItem(i)
		if item then
			if item:getId() == targetId and ForgeSystem.getItemTier(item) == 0 then
				return item
			elseif item:isContainer() then
				local nested = findDuplicateInContainer(item, targetId)
				if nested then
					return nested
				end
			end
		end
	end
	return nil
end

function ForgeSystem.findDuplicateInBackpack(player, itemId)
	local bp = player:getSlotItem(CONST_SLOT_BACKPACK)
	if not bp or not bp:isContainer() then
		return nil
	end
	return findDuplicateInContainer(bp, itemId)
end

local function chargeGold(player, amount)
	if player:removeMoney(amount) then
		return true
	end
	local bank = player:getBankBalance()
	if bank >= amount then
		player:setBankBalance(bank - amount)
		return true
	end
	return false
end

function ForgeSystem.formatGold(amount)
	if amount >= 1000000 then
		return string.format("%.2fkk", amount / 1000000):gsub("%.00kk", "kk")
	elseif amount >= 1000 then
		return string.format("%dk", math.floor(amount / 1000))
	end
	return tostring(amount) .. " gp"
end

function ForgeSystem.attemptUpgrade(player, slotConst, useFusion)
	if not ForgeSystem.isEnabled() then
		return false, "O sistema de Forge está temporariamente desativado pela administração."
	end

	local item = player:getSlotItem(slotConst)
	if not item then
		return false, "Não há nenhum equipamento neste slot."
	end

	local kind = ForgeSystem.classifyItem(item)
	if not kind then
		return false, "Este item não pode ser aprimorado na Forge."
	end

	local currentTier = ForgeSystem.getItemTier(item)
	if currentTier >= ForgeSystem.config.maxTier then
		return false, string.format("Este item já atingiu o Tier máximo (+%d)!", ForgeSystem.config.maxTier)
	end

	local nextTier = currentTier + 1
	local tierCfg = ForgeSystem.config.tiers[nextTier]
	local cost = useFusion and tierCfg.fusionGold or tierCfg.goldCost
	local chance = math.min(100, tierCfg.chance + (useFusion and ForgeSystem.config.fusionChanceBonus or 0))

	local sacrificeItem = nil
	if useFusion then
		sacrificeItem = ForgeSystem.findDuplicateInBackpack(player, item:getId())
		if not sacrificeItem then
			return false, string.format("Para fusão, você precisa de outro '%s' (Tier 0) dentro da sua backpack!", item:getType():getName())
		end
	end

	if not chargeGold(player, cost) then
		return false, string.format("Ouro insuficiente! Necessário: %s (na backpack ou no banco).", ForgeSystem.formatGold(cost))
	end

	if sacrificeItem then
		sacrificeItem:remove(1)
	end

	local roll = math.random(1, 100)
	local itemName = item:getType():getName()

	if roll <= chance then
		ForgeSystem.applyTierToItem(item, nextTier)
		player:getPosition():sendMagicEffect(CONST_ME_FIREWORK_RED)
		player:getPosition():sendMagicEffect(CONST_ME_HITBYFIRE)
		player:sendTextMessage(
			MESSAGE_EVENT_ADVANCE,
			string.format("[Forge] SUCESSO! Seu '%s' foi aprimorado para Tier +%d! (Chance: %d%%)", itemName, nextTier, chance)
		)
		if nextTier >= ForgeSystem.config.maxTier then
			Game.broadcastMessage(
				string.format("[FORGE] %s forjou um(a) %s [+%d] com sucesso!", player:getName(), itemName, nextTier),
				MESSAGE_EVENT_ADVANCE
			)
		end
		return true
	else
		player:getPosition():sendMagicEffect(CONST_ME_POFF)
		player:sendTextMessage(
			MESSAGE_EVENT_ADVANCE,
			string.format("[Forge] A forja falhou (%d%% de chance). Seu '%s' permaneceu seguro no Tier +%d.", chance, itemName, currentTier)
		)
		return true
	end
end

function ForgeSystem.getPlayerFatalChance(player)
	if not ForgeSystem.isEnabled() then
		return 0
	end
	local maxChance = 0
	local slots = {CONST_SLOT_LEFT, CONST_SLOT_RIGHT}
	for i = 1, #slots do
		local item = player:getSlotItem(slots[i])
		if item then
			local kind = ForgeSystem.classifyItem(item)
			if kind == "weapon" then
				local tier = ForgeSystem.getItemTier(item)
				if tier > 0 then
					maxChance = math.max(maxChance, tier * ForgeSystem.config.fatalChancePerTier)
				end
			end
		end
	end
	return maxChance
end

function ForgeSystem.getPlayerDodgeChance(player)
	if not ForgeSystem.isEnabled() then
		return 0
	end
	local total = 0
	local slots = {CONST_SLOT_HEAD, CONST_SLOT_ARMOR, CONST_SLOT_LEGS, CONST_SLOT_FEET, CONST_SLOT_LEFT, CONST_SLOT_RIGHT}
	for i = 1, #slots do
		local item = player:getSlotItem(slots[i])
		if item then
			local kind = ForgeSystem.classifyItem(item)
			if kind == "armor" or kind == "shield" then
				local tier = ForgeSystem.getItemTier(item)
				if tier > 0 then
					total = total + (tier * ForgeSystem.config.dodgeChancePerTier)
				end
			end
		end
	end
	return math.min(ForgeSystem.config.maxTotalDodgeChance, total)
end

function ForgeSystem.openWindow(player)
	local fatal = ForgeSystem.getPlayerFatalChance(player)
	local dodge = ForgeSystem.getPlayerDodgeChance(player)

	local header = string.format(
		"Seus bônus ativos: Fatal (Onslaught): %.1f%% | Esquiva (Ruse): %.1f%%\nSelecione um equipamento equipado para aprimorar (Ouro ou Fusão +20%% chance):",
		fatal, dodge
	)

	local window = ModalWindow(ForgeSystem.config.modalId, "Forge - Aprimoramento & Tier", header)
	local slotMap = {}
	local choiceIdx = 0

	for i = 1, #ForgeSystem.config.slots do
		local entry = ForgeSystem.config.slots[i]
		local item = player:getSlotItem(entry.slot)
		if item then
			local kind = ForgeSystem.classifyItem(item)
			if kind then
				choiceIdx = choiceIdx + 1
				slotMap[choiceIdx] = entry.slot
				local tier = ForgeSystem.getItemTier(item)
				local name = item:getType():getName()
				local label
				if tier >= ForgeSystem.config.maxTier then
					label = string.format("[%s] %s [+%d MAX]", entry.label, name, tier)
				else
					local cfg = ForgeSystem.config.tiers[tier + 1]
					local fusionChance = math.min(100, cfg.chance + ForgeSystem.config.fusionChanceBonus)
					label = string.format(
						"[%s] %s [+%d->+%d] Ouro:%s(%d%%) | Fusão:%s(%d%%)",
						entry.label, name, tier, tier + 1,
						ForgeSystem.formatGold(cfg.goldCost), cfg.chance,
						ForgeSystem.formatGold(cfg.fusionGold), fusionChance
					)
				end
				window:addChoice(choiceIdx, label)
			end
		end
	end

	if choiceIdx == 0 then
		window:addChoice(0, "Equipe uma arma, armadura, elmo, calça, bota ou escudo primeiro.")
	end

	ForgeSystem.viewerSlots[player:getGuid()] = slotMap

	if choiceIdx > 0 then
		window:addButton(ForgeSystem.config.buttons.upgradeGold, "Forjar (Ouro)")
		window:addButton(ForgeSystem.config.buttons.upgradeFusion, "Fundir Igual")
	end
	window:addButton(ForgeSystem.config.buttons.close, "Fechar")
	window:setDefaultEnterButton(choiceIdx > 0 and ForgeSystem.config.buttons.upgradeGold or ForgeSystem.config.buttons.close)
	window:setDefaultEscapeButton(ForgeSystem.config.buttons.close)

	window:sendToPlayer(player)
end
