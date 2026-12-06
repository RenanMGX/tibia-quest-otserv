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

-- Remove todos os itens equipados e mochilas de Rookgaard antes de entregar os itens de main.
function RookgaardLegacy.clearInventory(player)
	if not player then
		return false
	end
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
