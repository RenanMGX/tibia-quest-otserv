-- Legado de Rookgaard
-- Recompensa para quem escolheu o caminho mais longo (iniciar em Rookgaard)
-- e recebeu sua vocacao diante da Oracle.
--
-- Recompensas:
--  * Outfit "Citizen" com Full Addons 1 e 2 (cosmetico, permanente)
--  * Outfit inicial da vocacao escolhida com Full Addons 1 e 2 (cosmetico, permanente)
--  * Montaria "Donkey" (Burro) (cosmetico, permanente)
--  * Bencao da Ilha: as 5 bencaos concedidas gratuitamente na partida
--  * Vigor da Ilha: bonus permanente de vida, mana e capacidade, gravado no
--    proprio personagem
--  * Memoria de Rookgaard: bonus de experiencia e de skills ate o nivel maximo
--    configurado (aplica-se tambem a quem ja deixou a ilha antes desta mudanca)
--
-- IMPORTANTE: todas as recompensas sao intransferiveis. Nenhuma delas e um
-- item; tudo fica preso ao personagem e nao pode ser trocado, vendido,
-- jogado no chao ou entregue a outro jogador.

RookgaardLegacy = {
	storage = Storage.RookgaardApprenticeReward,

	citizenOutfits = {male = 128, female = 136},
	addons = 3,
	mountId = 13, -- Donkey

	-- Memoria de Rookgaard
	bonusMaxLevel = 50,     -- bonus ativo enquanto o nivel for MENOR que este valor
	expMultiplier = 1.20,   -- +20% de experiencia
	skillMultiplier = 1.20, -- +20% de tries em skills e magic level

	-- Bencao da Ilha
	blessings = {1, 2, 3, 4, 5},

	-- Vigor da Ilha (permanente, preso ao personagem)
	bonusHealth = 50,    -- +50 de vida maxima
	bonusMana = 50,      -- +50 de mana maxima
	bonusCapacity = 100, -- +100 oz de capacidade

	-- Outfit inicial de cada vocacao (Citizen ja e liberado para todos em outfits.xml)
	vocationOutfits = {
		[1] = {female = 138, male = 130}, -- Sorcerer -> Mage
		[2] = {female = 148, male = 144}, -- Druid -> Druid
		[3] = {female = 137, male = 129}, -- Paladin -> Hunter
		[4] = {female = 139, male = 131}, -- Knight -> Knight
		[5] = {female = 138, male = 130}, -- Master Sorcerer -> Mage
		[6] = {female = 148, male = 144}, -- Elder Druid -> Druid
		[7] = {female = 137, male = 129}, -- Royal Paladin -> Hunter
		[8] = {female = 139, male = 131}, -- Elite Knight -> Knight
	},

	oracleScroll = {
		itemId = 6119,
		actionId = 50725,
		storage = Storage.RookgaardOracleScroll or 50725,
		oracleFootPos = Position(32104, 32191, 6),
		name = "Pergaminho do Oráculo",
		description = "Uso único. Teleporta você diretamente para o pé da estátua da The Oracle em Rookgaard, sem restrições. Pessoal e intransferível.",
	},

	oracleScroll = {
		itemId = 6119,
		actionId = 50725,
		storage = Storage.RookgaardOracleScroll or 50725,
		oracleFootPos = Position(32104, 32191, 6),
		name = "Pergaminho do Oráculo",
		description = "Uso único. Teleporta você diretamente para o pé da estátua da The Oracle em Rookgaard, sem restrições. Pessoal e intransferível.",
	},
}

function RookgaardLegacy.grantVocationOutfit(player, addons)
	if not player then
		return false
	end
	local outfit = RookgaardLegacy.vocationOutfits[player:getVocation():getId()]
	if not outfit then
		return false
	end
	player:addOutfit(outfit.female)
	player:addOutfit(outfit.male)
	if addons and addons > 0 then
		player:addOutfitAddon(outfit.female, addons)
		player:addOutfitAddon(outfit.male, addons)
	end
	return true
end

-- Garante o outfit da classe (para quem tem vocacao) e remove outfit equipado
-- caso o jogador nao o possua mais (preservando tudo que foi obtido via quest/loja).
function RookgaardLegacy.syncPlayerOutfits(player)
	if not player then
		return false
	end

	RookgaardLegacy.grantVocationOutfit(player)

	if player:getGroup():getAccess() then
		return true
	end

	local current = player:getOutfit()
	if not player:hasOutfit(current.lookType, current.lookAddons) then
		if player:hasOutfit(current.lookType, 0) then
			current.lookAddons = 0
		else
			local fallback = RookgaardLegacy.vocationOutfits[player:getVocation():getId()] or {female = 136, male = 128}
			current.lookType = (player:getSex() == PLAYERSEX_FEMALE) and fallback.female or fallback.male
			current.lookAddons = 0
		end
		player:setOutfit(current)
	end
	return true
end

function RookgaardLegacy.hasMemory(player)
	if not player then
		return false
	end
	return player:getStorageValue(RookgaardLegacy.storage) == 1
		and player:getVocation():getId() ~= VOCATION_NONE
		and player:getLevel() < RookgaardLegacy.bonusMaxLevel
end

local function containerHasActionId(container, actionId)
	local items = container:getItems(true)
	if not items then
		return false
	end
	for _, subItem in ipairs(items) do
		if subItem:getActionId() == actionId then
			return true
		end
	end
	return false
end

function RookgaardLegacy.isOracleScroll(item)
	if not item then
		return false
	end
	local actionId = RookgaardLegacy.oracleScroll.actionId
	if item:getActionId() == actionId then
		return true
	end
	if item:isContainer() then
		return containerHasActionId(item, actionId)
	end
	return false
end

function RookgaardLegacy.grantOracleScroll(player)
	if not player or player:getVocation():getId() ~= 0 or player:getLevel() < 8 then
		return false
	end
	local cfg = RookgaardLegacy.oracleScroll
	if player:getStorageValue(cfg.storage) == 1 then
		return false
	end

	local scroll = player:addItem(cfg.itemId, 1, false)
	if not scroll then
		player:sendTextMessage(MESSAGE_STATUS_CONSOLE_ORANGE,
			"[The Oracle] Seu inventário está cheio! Libere 1 espaço na mochila e relogue para receber o Pergaminho do Oráculo.")
		return false
	end

	scroll:setActionId(cfg.actionId)
	scroll:setAttribute(ITEM_ATTRIBUTE_NAME, cfg.name)
	scroll:setAttribute(ITEM_ATTRIBUTE_DESCRIPTION, cfg.description)
	player:setStorageValue(cfg.storage, 1)

	player:sendTextMessage(MESSAGE_EVENT_ADVANCE,
		"Você recebeu o [Pergaminho do Oráculo] no seu inventário! Use-o a qualquer momento para ser teleportado diretamente para o pé da estátua da The Oracle, sem restrições.")
	player:sendTextMessage(MESSAGE_STATUS_CONSOLE_ORANGE,
		"[Pergaminho do Oráculo] Este item é de uso único (some ao usar), não pode ser jogado no chão nem repassado a outro jogador, e será apagado se você for para Main sem usá-lo.")
	return true
end

function RookgaardLegacy.removeOracleScroll(player)
	if not player then
		return false
	end
	local actionId = RookgaardLegacy.oracleScroll.actionId
	local removed = false
	local maxSlot = CONST_SLOT_STORE_INBOX or CONST_SLOT_AMMO
	for slot = CONST_SLOT_HEAD, maxSlot do
		local item = player:getSlotItem(slot)
		if item then
			if item:getActionId() == actionId then
				item:remove()
				removed = true
			elseif item:isContainer() then
				local subItems = item:getItems(true)
				if subItems then
					for _, subItem in ipairs(subItems) do
						if subItem:getActionId() == actionId then
							subItem:remove()
							removed = true
						end
					end
				end
			end
		end
	end
	return removed
end

local function containerHasActionId(container, actionId)
	local items = container:getItems(true)
	if not items then
		return false
	end
	for _, subItem in ipairs(items) do
		if subItem:getActionId() == actionId then
			return true
		end
	end
	return false
end

function RookgaardLegacy.isOracleScroll(item)
	if not item then
		return false
	end
	local actionId = RookgaardLegacy.oracleScroll.actionId
	if item:getActionId() == actionId then
		return true
	end
	if item:isContainer() then
		return containerHasActionId(item, actionId)
	end
	return false
end

function RookgaardLegacy.grantOracleScroll(player)
	if not player or player:getVocation():getId() ~= 0 or player:getLevel() < 8 then
		return false
	end
	local cfg = RookgaardLegacy.oracleScroll
	if player:getStorageValue(cfg.storage) == 1 then
		return false
	end

	local scroll = player:addItem(cfg.itemId, 1, false)
	if not scroll then
		player:sendTextMessage(MESSAGE_STATUS_CONSOLE_ORANGE,
			"[The Oracle] Seu inventário está cheio! Libere 1 espaço na mochila e relogue para receber o Pergaminho do Oráculo.")
		return false
	end

	scroll:setActionId(cfg.actionId)
	scroll:setAttribute(ITEM_ATTRIBUTE_NAME, cfg.name)
	scroll:setAttribute(ITEM_ATTRIBUTE_DESCRIPTION, cfg.description)
	player:setStorageValue(cfg.storage, 1)

	player:sendTextMessage(MESSAGE_EVENT_ADVANCE,
		"Você recebeu o [Pergaminho do Oráculo] no seu inventário! Use-o a qualquer momento para ser teleportado diretamente para o pé da estátua da The Oracle, sem restrições.")
	player:sendTextMessage(MESSAGE_STATUS_CONSOLE_ORANGE,
		"[Pergaminho do Oráculo] Este item é de uso único (some ao usar), não pode ser jogado no chão nem repassado a outro jogador, e será apagado se você for para Main sem usá-lo.")
	return true
end

function RookgaardLegacy.removeOracleScroll(player)
	if not player then
		return false
	end
	local actionId = RookgaardLegacy.oracleScroll.actionId
	local removed = false
	local maxSlot = CONST_SLOT_STORE_INBOX or CONST_SLOT_AMMO
	for slot = CONST_SLOT_HEAD, maxSlot do
		local item = player:getSlotItem(slot)
		if item then
			if item:getActionId() == actionId then
				item:remove()
				removed = true
			elseif item:isContainer() then
				local subItems = item:getItems(true)
				if subItems then
					for _, subItem in ipairs(subItems) do
						if subItem:getActionId() == actionId then
							subItem:remove()
							removed = true
						end
					end
				end
			end
		end
	end
	return removed
end

local COIN_VALUES = {
	[2148] = 1,     -- Gold Coin
	[2152] = 100,   -- Platinum Coin
	[2160] = 10000, -- Crystal Coin
}

local function sumCoinsInItem(item)
	if not item then
		return 0
	end
	local total = 0
	local value = COIN_VALUES[item:getId()]
	if value then
		total = total + (value * item:getCount())
	end
	if item:isContainer() then
		local subItems = item:getItems(true)
		if subItems then
			for _, subItem in ipairs(subItems) do
				local subValue = COIN_VALUES[subItem:getId()]
				if subValue then
					total = total + (subValue * subItem:getCount())
				end
			end
		end
	end
	return total
end

function RookgaardLegacy.depositAllCoins(player)
	if not player then
		return 0
	end
	local totalGold = 0
	for slot = CONST_SLOT_HEAD, CONST_SLOT_AMMO do
		totalGold = totalGold + sumCoinsInItem(player:getSlotItem(slot))
	end
	if totalGold > 0 then
		player:setBankBalance(player:getBankBalance() + totalGold)
		player:sendTextMessage(MESSAGE_STATUS_CONSOLE_BLUE,
			string.format("[Banco] Suas moedas de Rookgaard (%d gold coins) foram depositadas automaticamente na sua conta bancária antes da viagem.", totalGold))
	end
	return totalGold
end

-- Deposita todas as moedas no banco e depois remove os itens de Rookgaard antes de entregar os de main.
function RookgaardLegacy.clearInventory(player)
	if not player then
		return false
	end
	RookgaardLegacy.depositAllCoins(player)
	RookgaardLegacy.removeOracleScroll(player)
	for slot = CONST_SLOT_HEAD, CONST_SLOT_AMMO do
		local item = player:getSlotItem(slot)
		if item then
			item:remove()
		end
	end
	return true
end

-- Concede o legado completo. Retorna false se o jogador ja o recebeu.
function RookgaardLegacy.grant(player)
	if player:getStorageValue(RookgaardLegacy.storage) == 1 then
		return false
	end

	RookgaardLegacy.grantVocationOutfit(player, RookgaardLegacy.addons)
	player:addOutfitAddon(RookgaardLegacy.citizenOutfits.female, RookgaardLegacy.addons)
	player:addOutfitAddon(RookgaardLegacy.citizenOutfits.male, RookgaardLegacy.addons)
	player:addMount(RookgaardLegacy.mountId)

	for _, blessing in ipairs(RookgaardLegacy.blessings) do
		if not player:hasBlessing(blessing) then
			player:addBlessing(blessing)
		end
	end

	-- Vigor da Ilha: atributos gravados no personagem (salvos no banco)
	player:setMaxHealth(player:getMaxHealth() + RookgaardLegacy.bonusHealth)
	player:addHealth(RookgaardLegacy.bonusHealth)
	player:setMaxMana(player:getMaxMana() + RookgaardLegacy.bonusMana)
	player:addMana(RookgaardLegacy.bonusMana)
	player:setCapacity(player:getCapacity() + RookgaardLegacy.bonusCapacity * 100)

	player:setStorageValue(RookgaardLegacy.storage, 1)

	player:getPosition():sendMagicEffect(CONST_ME_HOLYAREA)
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Rookgaard does not forget those who walked the long road. You have unlocked the Citizen outfit and your vocation outfit (both with full addons), plus the Donkey mount.")
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "The island's blessing protects you (all 5 blessings).")
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("The Vigor of the Island flows through you: +%d max health, +%d max mana and +%d oz capacity, bound to you forever.",
		RookgaardLegacy.bonusHealth, RookgaardLegacy.bonusMana, RookgaardLegacy.bonusCapacity))
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("The Memory of Rookgaard guides you: +%d%% experience and +%d%% skill training until level %d.",
		math.floor((RookgaardLegacy.expMultiplier - 1) * 100 + 0.5),
		math.floor((RookgaardLegacy.skillMultiplier - 1) * 100 + 0.5),
		RookgaardLegacy.bonusMaxLevel))
	return true
end
