-- Sistema Central de Super Promocoes, Jornada e Afinidade Oculta
-- Codificacao obrigatoria: ISO-8859-1

CONST_ME_SOLAR_SUPERNOVA = CONST_ME_SOLAR_SUPERNOVA or 196
CONST_ME_EMBER_VORTEX = CONST_ME_EMBER_VORTEX or 197
CONST_ME_VOID_SINGULARITY = CONST_ME_VOID_SINGULARITY or 198
CONST_ME_GAIA_BLOOM = CONST_ME_GAIA_BLOOM or 199
CONST_ME_CRYSTAL_SHATTER = CONST_ME_CRYSTAL_SHATTER or 200
CONST_ME_SERAPH_DECREE = CONST_ME_SERAPH_DECREE or 201
CONST_ME_IRON_AEGIS = CONST_ME_IRON_AEGIS or 202
CONST_ME_CRIMSON_REND = CONST_ME_CRIMSON_REND or 203

CONST_ANI_SOLAR_LANCE = CONST_ANI_SOLAR_LANCE or 60
CONST_ANI_VOID_ORB = CONST_ANI_VOID_ORB or 61
CONST_ANI_SERAPH_BOLT = CONST_ANI_SERAPH_BOLT or 62

SuperPromotions = SuperPromotions or {}

SuperPromotions.config = {
	requiredLevel = 400,
	requiredKills = 20,
	npcName = "Archon Aurelius",
	npcPos = Position(32342, 32269, 6),
	crystalItemId = 9942,
	crystalActionId = 65001,
	sealItemId = 9980,
	sealActionId = 65002,
	summonCooldownSec = 60,
	sentinelTimeoutMs = 5 * 60 * 1000,
	opcode = 54,
	affinityHudOpcode = 55,
	modalSelectId = 7950,
	modalConfirmId = 7951,
	buttons = {
		select = 1,
		cancel = 2,
		confirm = 1,
		back = 2
	},
	storages = {
		stage = 650000,          -- -1/0 = nao iniciado, 1 = prova ativa, 2 = selo obtido, 3 = ascendido
		kills = 650001,          -- 0..20 abates
		sentinelKilled = 650002, -- 1 = derrotou Ascension Sentinel
		chosenVoc = 650003,      -- 11..18
		summonCooldown = 650004, -- os.time()
		pendingChoice = 650005,  -- escolha temporaria entre modais
		inArena = 650014,        -- 1 enquanto o jogador esta na arena instanciada
		arenaSlot = 650015,      -- indice do slot ocupado
		trialFailed = 650016,    -- 1 quando morreu ou desconectou na arena
		returnX = 650017,
		returnY = 650018,
		returnZ = 650019,
		voidAegisUntil = 650011,
		wardenWardUntil = 650012,
		templarBastionUntil = 650013,
		sovereignPotionCd = 650020,
		infernoOverdriveUntil = 650021,
		voidPactUntil = 650022,
		terraSanctuaryUntil = 650023,
		frostSurgeUntil = 650024,
		holyFocusUntil = 650025,
		ironStanceUntil = 650026,
		bloodFrenzyUntil = 650027,
		templarCitadelUntil = 650028
	}
}

SuperPromotions.ARENA_CONFIG = {
	originX = 28100,
	originY = 28100,
	z = 7,
	spacing = 60,
	cols = 10,
	maxRadius = 10,
	durationSec = 300
}

SuperPromotions.CLASS_TRIALS = {
	[5] = {
		bossName = "Ascension Archon Pyrovox",
		arenaName = "Arena Arcana",
		radius = 8,
		ground = 407,        -- black marble floor
		accentGround = 406,  -- white marble floor
		wallH = 1025,
		wallV = 1026,
		pillarItem = 1515,   -- marble pillar
		pillars = { {-4, -4}, {4, -4}, {-4, 4}, {4, 4} }
	},
	[6] = {
		bossName = "Ascension Elder Sylvanor",
		arenaName = "Arena da Natureza",
		radius = 8,
		ground = 424,        -- stone tile
		accentGround = 106,  -- grass
		wallH = 1025,
		wallV = 1026,
		pillarItem = 2700,   -- fir tree
		pillars = { {-4, -4}, {4, -4}, {-4, 4}, {4, 4} }
	},
	[7] = {
		bossName = "Ascension Duelist Valkorath",
		arenaName = "Arena do Horizonte",
		radius = 9,
		ground = 414,        -- tiled floor
		accentGround = 406,  -- white marble floor
		wallH = 1025,
		wallV = 1026,
		pillarItem = 1515,
		pillars = { {-5, -5}, {5, -5}, {-5, 5}, {5, 5} }
	},
	[8] = {
		bossName = "Ascension Juggernaut Ferronox",
		arenaName = "Arena de Ferro",
		radius = 7,
		ground = 431,        -- stone floor
		accentGround = 424,  -- stone tile
		wallH = 1025,
		wallV = 1026,
		pillarItem = 1515,
		pillars = {}         -- duelo corpo a corpo aberto e justo para Knight
	}
}

SuperPromotions.TRIAL_BOSS_NAMES = {
	["ascension sentinel"] = true,
	["ascension archon pyrovox"] = true,
	["ascension elder sylvanor"] = true,
	["ascension duelist valkorath"] = true,
	["ascension juggernaut ferronox"] = true
}

SuperPromotions.activeArenas = SuperPromotions.activeArenas or {}

SuperPromotions.CLASSES = {
	[11] = {
		id = 11,
		name = "Inferno Sorcerer",
		parentVocId = 5,
		parentName = "Master Sorcerer",
		baseVocId = 1,
		archetype = "Piromante da Forja Solar",
		shortDesc = "Acumula Calor Arcano (0-5) em magias de Fogo para detonar queimaduras com Ruptura Termica.",
		spells = {
			"exevo ignis (Ignis Lance - Lvl 400)",
			"exevo max flam (Infernal Cataclysm - Lvl 430)",
			"utamo gran flam (Solar Overdrive - Lvl 470)",
			"exevo meteor flam (Cinder Meteor - Lvl 515)",
			"exori detonate flam (Thermal Rupture - Lvl 560)",
			"exevo ultimas flam (Supernova Apocalypse - Lvl 610)"
		}
	},
	[12] = {
		id = 12,
		name = "Void Sorcerer",
		parentVocId = 5,
		parentName = "Master Sorcerer",
		baseVocId = 1,
		archetype = "Tecelao do Vazio",
		shortDesc = "Vortice gravitacional que atrai monstros, selos entropicos e sinergia nativa com Mana Shield.",
		spells = {
			"exori umbra (Rift Bolt - Lvl 400)",
			"exevo max mort (Abyssal Singularity - Lvl 430)",
			"utamo gran vita (Aegis of the Void - Lvl 470)",
			"exevo umbra lux (Entropic Collapse - Lvl 515)",
			"exevo drain mort (Soul Devourer - Lvl 560)",
			"exevo ultimas mort (Cosmic Eclipse - Lvl 610)"
		}
	},
	[13] = {
		id = 13,
		name = "Terra Druid",
		parentVocId = 6,
		parentName = "Elder Druid",
		baseVocId = 2,
		archetype = "Guardiao Simbiotico",
		shortDesc = "Invoca Broto de Gaia pulsante no campo, purifica debuffs em grupo e escala venenos por ML.",
		spells = {
			"exori silva (Thorn Pierce - Lvl 400)",
			"exura max sio (Sanctuary Bloom - Lvl 425)",
			"exevo silva hur (Bramble Wave - Lvl 460)",
			"utevo silva (Grove Totem - Lvl 495)",
			"utamo silva (Barkskin Aegis - Lvl 530)",
			"exevo gran silva (Gaia Wrath - Lvl 570)",
			"exevo ultimas tera (Worldtree Cataclysm - Lvl 610)"
		}
	},
	[14] = {
		id = 14,
		name = "Frost Druid",
		parentVocId = 6,
		parentName = "Elder Druid",
		baseVocId = 2,
		archetype = "Soberano Criogenico",
		shortDesc = "Aplica Cristalizacao glacial e estilhaca inimigos congelados em cadeia (sem cura de grupo).",
		spells = {
			"exori glacies (Cryo Lance - Lvl 400)",
			"exevo glacies hur (Glacial Cone - Lvl 440)",
			"utani gran frigo (Permafrost Surge - Lvl 475)",
			"exevo max frigo (Glacial Shatter - Lvl 515)",
			"exevo gran glacies (Rime Cascade - Lvl 560)",
			"exevo ultimas frigo (Absolute Borealis - Lvl 610)"
		}
	},
	[15] = {
		id = 15,
		name = "Holy Paladin",
		parentVocId = 7,
		parentName = "Royal Paladin",
		baseVocId = 3,
		archetype = "Atirador Serafico",
		shortDesc = "Acumula Selos Seraficos (1-3) a distancia e detona em dano Holy que ignora armadura.",
		spells = {
			"exori seraph con (Seraphic Arrow - Lvl 400)",
			"exevo max san (Judgement Volley - Lvl 435)",
			"utito gran san (Radiant Focus - Lvl 475)",
			"exevo lux san (Luminous Cascade - Lvl 515)",
			"exori gran san (Divine Lance - Lvl 560)",
			"exevo ultimas san (Heaven Decree - Lvl 610)"
		}
	},
	[16] = {
		id = 16,
		name = "Iron Paladin",
		parentVocId = 7,
		parentName = "Royal Paladin",
		baseVocId = 3,
		archetype = "Sentinela do Bastiao",
		shortDesc = "Off-tank de box que gera Cargas de Bastiao e Barreira Runica para disparar o Canhao.",
		spells = {
			"exura max san (Aegis Benediction - Lvl 400)",
			"exori max con (Sanctified Spearstorm - Lvl 435)",
			"exeta sentinel res (Sanctified Guard - Lvl 475)",
			"utamo sentinel (Ironwarden Stance - Lvl 510)",
			"exori bastion con (Bulwark Cannon - Lvl 555)",
			"exevo ultimas warden (Colossus Judgement - Lvl 605)"
		}
	},
	[17] = {
		id = 17,
		name = "Blood Knight",
		parentVocId = 8,
		parentName = "Elite Knight",
		baseVocId = 4,
		archetype = "Carrasco Carmesim",
		shortDesc = "Sacrifica HP atual em combos de alto risco para estourar Hemorragias e executar feridos.",
		spells = {
			"exori sanguis (Hemorrhage Strike - Lvl 400)",
			"exori max (Cataclysmic Cleave - Lvl 445)",
			"utito sanguis (Bloodlust Ascendant - Lvl 490)",
			"exori rush (Savage Leap - Lvl 540)",
			"exori ultimas gore (Carnage Apocalypse - Lvl 600)"
		}
	},
	[18] = {
		id = 18,
		name = "Templar Knight",
		parentVocId = 8,
		parentName = "Elite Knight",
		baseVocId = 4,
		archetype = "Muralha da Cruzada",
		shortDesc = "Tanque ancora de grupo: provoca 3x3, projeta barreira em aliados e escala por Shielding.",
		spells = {
			"exori aegis (Aegis Bash - Lvl 400)",
			"exeta max res (Templar Decree - Lvl 435)",
			"utamo citadel (Radiant Citadel - Lvl 480)",
			"exura citadel ico (Consecrated Recovery - Lvl 525)",
			"exori justiciar (Justiciar Hammer - Lvl 565)",
			"exori ultimas aegis (Sovereign Crusade - Lvl 610)"
		}
	}
}

SuperPromotions.BRANCHES = {
	[5] = { 11, 12 },
	[6] = { 13, 14 },
	[7] = { 15, 16 },
	[8] = { 17, 18 }
}

SuperPromotions.TRIAL_MONSTERS = {
	["demon"] = true,
	["hellhound"] = true,
	["juggernaut"] = true,
	["grim reaper"] = true,
	["fury"] = true,
	["vexclaw"] = true,
	["grimeleech"] = true,
	["hellflayer"] = true,
	["frazzlemaw"] = true,
	["guzzlemaw"] = true,
	["dawnfire asura"] = true,
	["midnight asura"] = true,
	["dark torturer"] = true,
	["blightwalker"] = true,
	["undead dragon"] = true,
	["draken elite"] = true,
	["draken abomination"] = true,
	["silencer"] = true,
	["retching horror"] = true,
	["choking fear"] = true
}

SuperPromotions.activeSentinels = SuperPromotions.activeSentinels or {}
SuperPromotions.AFFINITY_ITEMS = SuperPromotions.AFFINITY_ITEMS or {}

function SuperPromotions.isSuperPromoted(player)
	if not player then
		return false
	end
	local vocId = player:getVocation():getId()
	return SuperPromotions.CLASSES[vocId] ~= nil
end

function SuperPromotions.getClassInfo(vocId)
	return SuperPromotions.CLASSES[vocId]
end

local FORBIDDEN_SOULBOUND_CONTAINERS = {
	[2589] = true,  -- Depot Locker
	[2590] = true,
	[2591] = true,
	[2592] = true,
	[2594] = true,  -- Depot Chest
	[2595] = true,  -- Parcel
	[2596] = true,  -- Stamped Parcel
	[2597] = true,  -- Letter
	[2598] = true,  -- Stamped Letter
	[2599] = true,  -- Label
	[14404] = true, -- Mail / Inbox box
	[14405] = true,
	[21518] = true, -- Reward Container
	[25452] = true, -- Depot Null
	[25968] = true, -- Reward Chest
	[26052] = true, -- Store Inbox
	[26377] = true  -- Gold Pouch
}
for depotId = 25453, 25470 do
	FORBIDDEN_SOULBOUND_CONTAINERS[depotId] = true
end

local function isForbiddenSoulboundContainerId(itemId)
	return FORBIDDEN_SOULBOUND_CONTAINERS[itemId] == true
end

local function isDirectSoulboundItem(item)
	if not item then
		return false
	end
	local aid = item:getActionId()
	return aid == SuperPromotions.config.crystalActionId or aid == SuperPromotions.config.sealActionId
end

local function collectSoulboundItems(item, outList)
	if not item then
		return
	end
	if isDirectSoulboundItem(item) then
		outList[#outList + 1] = item
	end
	if item:isContainer() and item.getSize then
		for i = 0, item:getSize() - 1 do
			local child = item:getItem(i)
			if child then
				collectSoulboundItems(child, outList)
			end
		end
	end
end

function SuperPromotions.isSoulboundQuestItem(item)
	if not item then
		return false
	end
	if isDirectSoulboundItem(item) then
		return true
	end
	if item:isContainer() and item.getSize then
		for i = 0, item:getSize() - 1 do
			local child = item:getItem(i)
			if child and SuperPromotions.isSoulboundQuestItem(child) then
				return true
			end
		end
	end
	return false
end

function SuperPromotions.getQuestItemOwner(item)
	if not item or not item.getAttribute then
		return nil
	end
	local raw = item:getAttribute(ITEM_ATTRIBUTE_SPECIAL)
	if type(raw) == "string" and #raw > 0 then
		local owner = tonumber(raw:match("^superPromoOwner:(%d+)$")) or tonumber(raw)
		if owner and owner > 0 then
			return owner
		end
	end
	return nil
end

local function canStampLegacyQuestItem(player, item)
	if not player or not item then
		return false
	end
	local st = SuperPromotions.config.storages
	local aid = item:getActionId()
	if aid == SuperPromotions.config.crystalActionId then
		return player:getStorageValue(st.stage) == 1 and player:getStorageValue(st.kills) >= SuperPromotions.config.requiredKills and not SuperPromotions.isSuperPromoted(player)
	elseif aid == SuperPromotions.config.sealActionId then
		return (player:getStorageValue(st.stage) == 2 or player:getStorageValue(st.sentinelKilled) == 1) and not SuperPromotions.isSuperPromoted(player)
	end
	return false
end

function SuperPromotions.stampQuestItemOwner(player, item)
	if not player or not item or not item.setAttribute then
		return
	end
	item:setAttribute(ITEM_ATTRIBUTE_SPECIAL, "superPromoOwner:" .. tostring(player:getGuid()))
	local desc = item:getAttribute(ITEM_ATTRIBUTE_DESCRIPTION) or ""
	if not desc:find("Vinculado exclusivamente ao personagem:", 1, true) then
		if #desc > 0 then
			desc = desc .. "\n"
		end
		item:setAttribute(ITEM_ATTRIBUTE_DESCRIPTION, desc .. "[Vinculado exclusivamente ao personagem: " .. player:getName() .. " - Intransferível]")
	end
end

function SuperPromotions.isQuestItemOwnedBy(player, item)
	if not player or not item then
		return false
	end
	local list = {}
	collectSoulboundItems(item, list)
	if #list == 0 then
		return false
	end
	local guid = player:getGuid()
	for i = 1, #list do
		local qItem = list[i]
		local ownerGuid = SuperPromotions.getQuestItemOwner(qItem)
		if ownerGuid then
			if ownerGuid ~= guid then
				return false
			end
		elseif canStampLegacyQuestItem(player, qItem) then
			SuperPromotions.stampQuestItemOwner(player, qItem)
		else
			return false
		end
	end
	return true
end

local function collectPersonalInboxes(player)
	local boxes = {}
	if not player then
		return boxes
	end
	if CONST_SLOT_STORE_INBOX and player.getSlotItem then
		local storeInbox = player:getSlotItem(CONST_SLOT_STORE_INBOX)
		if type(storeInbox) == "userdata" and storeInbox.getSize then
			boxes[#boxes + 1] = storeInbox
		end
	end
	if player.getInbox then
		local mailInbox = player:getInbox()
		if type(mailInbox) == "userdata" and mailInbox.getSize then
			local duplicate = false
			for i = 1, #boxes do
				if boxes[i] == mailInbox then
					duplicate = true
					break
				end
			end
			if not duplicate then
				boxes[#boxes + 1] = mailInbox
			end
		end
	end
	return boxes
end

local function isQuestItemValidForState(player, item)
	if not player or not item then
		return false
	end
	local st = SuperPromotions.config.storages
	local stage = player:getStorageValue(st.stage)
	local kills = player:getStorageValue(st.kills)
	local sentinelKilled = player:getStorageValue(st.sentinelKilled)
	local aid = item:getActionId()
	if aid == SuperPromotions.config.crystalActionId then
		return stage == 1 and kills >= SuperPromotions.config.requiredKills and sentinelKilled ~= 1
	elseif aid == SuperPromotions.config.sealActionId then
		return stage == 2 or sentinelKilled == 1
	end
	return false
end

function SuperPromotions.sanitizePlayerQuestItems(player)
	if not player or not player:isPlayer() then
		return
	end
	local roots = {}
	for slot = CONST_SLOT_HEAD, CONST_SLOT_AMMO do
		local slotItem = player:getSlotItem(slot)
		if slotItem then
			roots[#roots + 1] = slotItem
		end
	end
	local inboxes = collectPersonalInboxes(player)
	for i = 1, #inboxes do
		roots[#roots + 1] = inboxes[i]
	end
	if player.getDepotChest then
		for depotId = 1, 18 do
			local ok, depotChest = pcall(function() return player:getDepotChest(depotId, false) end)
			if ok and depotChest then
				roots[#roots + 1] = depotChest
			end
		end
	end
	local list = {}
	for i = 1, #roots do
		collectSoulboundItems(roots[i], list)
	end
	local guid = player:getGuid()
	local isAscended = SuperPromotions.isSuperPromoted(player) or player:getStorageValue(SuperPromotions.config.storages.stage) == 3
	for i = 1, #list do
		local qItem = list[i]
		local ownerGuid = SuperPromotions.getQuestItemOwner(qItem)
		if isAscended or not isQuestItemValidForState(player, qItem) then
			qItem:remove(qItem:getCount())
		elseif ownerGuid then
			if ownerGuid ~= guid then
				qItem:remove(qItem:getCount())
			end
		elseif canStampLegacyQuestItem(player, qItem) then
			SuperPromotions.stampQuestItemOwner(player, qItem)
		else
			qItem:remove(qItem:getCount())
		end
	end
end

function SuperPromotions.canMoveQuestItem(player, item, fromPosition, toPosition)
	if not player or not item then
		return false
	end
	if not SuperPromotions.isQuestItemOwnedBy(player, item) then
		player:sendCancelMessage("Este item sagrado está vinculado a outro personagem e não pode ser transferido.")
		return false
	end
	if toPosition.x ~= CONTAINER_POSITION then
		player:sendCancelMessage("Este item sagrado é vinculado ao seu personagem e não pode ser jogado no chão, correio ou terceiros.")
		return false
	end
	if bit.band(toPosition.y, 0x40) == 0 then
		if toPosition.y < CONST_SLOT_HEAD or toPosition.y > CONST_SLOT_AMMO then
			player:sendCancelMessage("Este item sagrado não pode ser movido para esse slot.")
			return false
		end
		local slotItem = player:getSlotItem(toPosition.y)
		if slotItem and isForbiddenSoulboundContainerId(slotItem:getId()) then
			player:sendCancelMessage("Este item sagrado só pode permanecer em suas mochilas pessoais.")
			return false
		end
		return true
	end
	local destContainer = player:getContainerById(toPosition.y - 64)
	if not destContainer or destContainer:getTopParent() ~= player then
		player:sendCancelMessage("Este item sagrado não pode ser guardado em depot, baú ou recipiente externo.")
		return false
	end
	if destContainer.getItem then
		local subItem = destContainer:getItem(toPosition.z)
		if subItem and subItem:isContainer() and isForbiddenSoulboundContainerId(subItem:getId()) then
			player:sendCancelMessage("Este item sagrado não pode ser colocado em parcel, carta ou compartimento bloqueado.")
			return false
		end
	end
	local cur = destContainer
	while cur and cur ~= player do
		if cur.getId and isForbiddenSoulboundContainerId(cur:getId()) then
			player:sendCancelMessage("Este item sagrado não pode ser colocado em parcel, carta, depot ou store inbox.")
			return false
		end
		cur = cur.getParent and cur:getParent() or nil
	end
	return true
end

local function findQuestItemInContainer(container, player, itemId, actionId)
	if not container or not container.getSize then
		return nil
	end
	for i = 0, container:getSize() - 1 do
		local child = container:getItem(i)
		if child then
			if child:getId() == itemId and child:getActionId() == actionId and SuperPromotions.isQuestItemOwnedBy(player, child) then
				return child
			end
			if child:isContainer() then
				local nested = findQuestItemInContainer(child, player, itemId, actionId)
				if nested then
					return nested
				end
			end
		end
	end
	return nil
end

function SuperPromotions.findQuestItem(player, itemId, actionId)
	if not player then
		return nil
	end
	for slot = CONST_SLOT_HEAD, CONST_SLOT_AMMO do
		local slotItem = player:getSlotItem(slot)
		if slotItem then
			if slotItem:getId() == itemId and slotItem:getActionId() == actionId and SuperPromotions.isQuestItemOwnedBy(player, slotItem) then
				return slotItem
			end
			if slotItem:isContainer() then
				local found = findQuestItemInContainer(slotItem, player, itemId, actionId)
				if found then
					return found
				end
			end
		end
	end
	local inboxes = collectPersonalInboxes(player)
	for i = 1, #inboxes do
		local found = findQuestItemInContainer(inboxes[i], player, itemId, actionId)
		if found then
			return found
		end
	end
	return nil
end

local function deliverQuestItem(player, itemId, actionId, customName, customDesc)
	local item = Game.createItem(itemId, 1)
	if not item then
		return false
	end
	item:setActionId(actionId)
	item:setAttribute(ITEM_ATTRIBUTE_NAME, customName)
	item:setAttribute(ITEM_ATTRIBUTE_DESCRIPTION, customDesc .. "\n[Vinculado exclusivamente ao personagem: " .. player:getName() .. " - Intransferível]")
	item:setAttribute(ITEM_ATTRIBUTE_SPECIAL, "superPromoOwner:" .. tostring(player:getGuid()))

	if player:addItemEx(item, false) == RETURNVALUE_NOERROR then
		return true
	end
	local inboxes = collectPersonalInboxes(player)
	for i = 1, #inboxes do
		local inbox = inboxes[i]
		if inbox and inbox.addItemEx and inbox:addItemEx(item, FLAG_NOLIMIT) == RETURNVALUE_NOERROR then
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "[Super Promoção] Sua mochila estava cheia; o item '" .. customName .. "' foi enviado para sua Inbox.")
			return true
		end
	end
	item:remove()
	return false
end

function SuperPromotions.giveTrialCrystal(player)
	if SuperPromotions.findQuestItem(player, SuperPromotions.config.crystalItemId, SuperPromotions.config.crystalActionId) then
		return true
	end
	return deliverQuestItem(
		player,
		SuperPromotions.config.crystalItemId,
		SuperPromotions.config.crystalActionId,
		"Cristal da Provação",
		"Um cristal vibrante ligado ao Juramento da Ascensão. Use-o para ser teleportado à Arena Instanciada da sua classe e enfrentar seu Guardião."
	)
end

function SuperPromotions.giveAscensionSeal(player)
	if SuperPromotions.findQuestItem(player, SuperPromotions.config.sealItemId, SuperPromotions.config.sealActionId) then
		return true
	end
	return deliverQuestItem(
		player,
		SuperPromotions.config.sealItemId,
		SuperPromotions.config.sealActionId,
		"Selo da Ascensão",
		"Um selo imaculado conquistado na Arena da Ascensão. Entregue-o a Archon Aurelius na sacada PZ de Thais (32342, 32269, 6) para escolher sua Super Promoção."
	)
end

local function getArenaSlotOrigin(slotIdx)
	local cfg = SuperPromotions.ARENA_CONFIG
	local idx0 = slotIdx - 1
	local col = idx0 % cfg.cols
	local row = math.floor(idx0 / cfg.cols)
	return Position(cfg.originX + col * cfg.spacing, cfg.originY + row * cfg.spacing, cfg.z)
end

local function getArenaSlotFromPos(pos)
	if not pos then
		return nil
	end
	local cfg = SuperPromotions.ARENA_CONFIG
	if pos.z ~= cfg.z then
		return nil
	end
	local relX = pos.x - cfg.originX
	local relY = pos.y - cfg.originY
	if relX < -cfg.maxRadius or relY < -cfg.maxRadius then
		return nil
	end
	local col = math.floor((relX + math.floor(cfg.spacing / 2)) / cfg.spacing)
	local row = math.floor((relY + math.floor(cfg.spacing / 2)) / cfg.spacing)
	if col < 0 or col >= cfg.cols or row < 0 or row > 20 then
		return nil
	end
	local cx = cfg.originX + col * cfg.spacing
	local cy = cfg.originY + row * cfg.spacing
	if math.abs(pos.x - cx) <= cfg.maxRadius and math.abs(pos.y - cy) <= cfg.maxRadius then
		return row * cfg.cols + col + 1
	end
	return nil
end

local function isPositionInArenaRegion(pos)
	return getArenaSlotFromPos(pos) ~= nil
end

function SuperPromotions.isArenaStaff(player)
	if not player or not player:isPlayer() then
		return false
	end
	local group = player:getGroup()
	if group and (group:getAccess() or group:getId() >= 4) then
		return true
	end
	if StaffRoles and StaffRoles.hasRole and StaffRoles.hasRole(player, StaffRoles.GAMEMASTER) then
		return true
	end
	return false
end

local function getSafeTemplePos(player)
	local town = player and player.getTown and player:getTown()
	local tPos = town and town.getTemplePosition and town:getTemplePosition()
	if tPos and tPos.x and tPos.x > 0 then
		return tPos
	end
	return SuperPromotions.config.npcPos
end

local function getSavedReturnPos(player)
	local st = SuperPromotions.config.storages
	local rx = player:getStorageValue(st.returnX)
	local ry = player:getStorageValue(st.returnY)
	local rz = player:getStorageValue(st.returnZ)
	if rx > 0 and ry > 0 and rz >= 0 then
		local p = Position(rx, ry, rz)
		if not isPositionInArenaRegion(p) and Tile(p) then
			return p
		end
	end
	return SuperPromotions.config.npcPos
end

local function clearSavedReturnPos(player)
	local st = SuperPromotions.config.storages
	player:setStorageValue(st.returnX, -1)
	player:setStorageValue(st.returnY, -1)
	player:setStorageValue(st.returnZ, -1)
end

local function cleanArenaSlotContents(slotIdx)
	local origin = getArenaSlotOrigin(slotIdx)
	local maxR = SuperPromotions.ARENA_CONFIG.maxRadius
	for dx = -maxR, maxR do
		for dy = -maxR, maxR do
			local pos = Position(origin.x + dx, origin.y + dy, origin.z)
			local tile = Tile(pos)
			if tile then
				local creatures = tile:getCreatures()
				if creatures then
					for i = 1, #creatures do
						local c = creatures[i]
						if c and c:isMonster() then
							SuperPromotions.activeSentinels[c:getId()] = nil
							c:remove()
						end
					end
				end
				local items = tile:getItems()
				if items then
					for i = 1, #items do
						local it = items[i]
						if it then
							it:remove()
						end
					end
				end
			end
		end
	end
end

local function buildArenaSlot(slotIdx, vocId)
	local trial = SuperPromotions.CLASS_TRIALS[vocId]
	if not trial then
		return nil
	end
	local origin = getArenaSlotOrigin(slotIdx)
	local maxR = SuperPromotions.ARENA_CONFIG.maxRadius
	local r = trial.radius

	cleanArenaSlotContents(slotIdx)

	-- Garante o chao limpo em toda a zona da arena e cria os limites justos desta classe
	for dx = -maxR, maxR do
		for dy = -maxR, maxR do
			local pos = Position(origin.x + dx, origin.y + dy, origin.z)
			local tile = Tile(pos) or Game.createTile(pos, true)
			if tile then
				local desiredGround = trial.ground
				if math.abs(dx) <= 2 and math.abs(dy) <= 2 then
					desiredGround = trial.accentGround
				end
				local g = tile:getGround()
				if g and g:getId() ~= desiredGround then
					g:remove()
					g = nil
				end
				if not g and math.abs(dx) <= r and math.abs(dy) <= r then
					tile:addItem(desiredGround, 1, FLAG_NOLIMIT)
				end

				if math.abs(dx) <= r and math.abs(dy) <= r then
					if dx == -r or dx == r then
						tile:addItem(trial.wallV, 1, FLAG_NOLIMIT)
					elseif dy == -r or dy == r then
						tile:addItem(trial.wallH, 1, FLAG_NOLIMIT)
					end
				end
			end
		end
	end

	-- Braseiros iluminados nos 4 cantos internos
	local cornerOff = r - 1
	for _, cOff in ipairs({ {-cornerOff, -cornerOff}, {cornerOff, -cornerOff}, {-cornerOff, cornerOff}, {cornerOff, cornerOff} }) do
		local cPos = Position(origin.x + cOff[1], origin.y + cOff[2], origin.z)
		local cTile = Tile(cPos)
		if cTile then
			cTile:addItem(1484, 1, FLAG_NOLIMIT)
		end
	end

	-- Pilares taticos especificos da vocacao (sem obstruir melee de Knight)
	for _, pOff in ipairs(trial.pillars) do
		local pPos = Position(origin.x + pOff[1], origin.y + pOff[2], origin.z)
		local pTile = Tile(pPos)
		if pTile then
			pTile:addItem(trial.pillarItem, 1, FLAG_NOLIMIT)
		end
	end

	return origin, trial
end

local function releaseArenaSlot(slotIdx)
	local info = SuperPromotions.activeArenas[slotIdx]
	if info then
		if info.bossId then
			local b = Monster(info.bossId)
			if b then
				b:getPosition():sendMagicEffect(CONST_ME_POFF)
				b:remove()
			end
			SuperPromotions.activeSentinels[info.bossId] = nil
		end
		SuperPromotions.activeArenas[slotIdx] = nil
	end
	cleanArenaSlotContents(slotIdx)
end

local function releaseArenasOwnedBy(guid)
	for slotIdx, info in pairs(SuperPromotions.activeArenas) do
		if info.ownerGuid == guid then
			releaseArenaSlot(slotIdx)
		end
	end
	for mid, info in pairs(SuperPromotions.activeSentinels) do
		if info.ownerGuid == guid then
			local m = Monster(mid)
			if m then
				m:remove()
			end
			SuperPromotions.activeSentinels[mid] = nil
		end
	end
end

local function isArenaSlotBusy(slotIdx)
	local info = SuperPromotions.activeArenas[slotIdx]
	if not info then
		return false
	end
	local now = os.time()
	if info.deadline and now > info.deadline then
		releaseArenaSlot(slotIdx)
		return false
	end
	local owner = nil
	for _, online in ipairs(Game.getPlayers()) do
		if online:getGuid() == info.ownerGuid then
			owner = online
			break
		end
	end
	if not owner then
		releaseArenaSlot(slotIdx)
		return false
	end
	local pSlot = getArenaSlotFromPos(owner:getPosition())
	if pSlot ~= slotIdx then
		releaseArenaSlot(slotIdx)
		return false
	end
	return true
end

local function allocateArenaSlot()
	for slotIdx = 1, 100 do
		if not isArenaSlotBusy(slotIdx) then
			return slotIdx
		end
	end
	return nil
end

local function teleportPlayerAfterVictory(playerId, slotIdx)
	local player = Player(playerId)
	if player then
		local dest = getSavedReturnPos(player)
		clearSavedReturnPos(player)
		player:setStorageValue(SuperPromotions.config.storages.arenaSlot, -1)
		player:getPosition():sendMagicEffect(CONST_ME_TELEPORT)
		player:teleportTo(dest)
		dest:sendMagicEffect(CONST_ME_HOLYAREA)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "[Super Promoção] Você retornou vitorioso da arena com o Selo da Ascensão! Fale com Archon Aurelius ({seal} ou {choose}).")
	end
	if slotIdx then
		releaseArenaSlot(slotIdx)
	end
end

local function handleArenaTimeout(slotIdx)
	local info = SuperPromotions.activeArenas[slotIdx]
	if not info then
		return
	end
	local owner = nil
	for _, online in ipairs(Game.getPlayers()) do
		if online:getGuid() == info.ownerGuid then
			owner = online
			break
		end
	end
	releaseArenaSlot(slotIdx)
	if owner then
		local st = SuperPromotions.config.storages
		owner:setStorageValue(st.inArena, -1)
		owner:setStorageValue(st.arenaSlot, -1)
		owner:setStorageValue(st.trialFailed, -1)
		clearSavedReturnPos(owner)
		if SuperPromotions.isArenaStaff(owner) then
			owner:sendTextMessage(MESSAGE_EVENT_ADVANCE, "[Prova da Ascensão - Staff] O tempo desta instância expirou; como Staff, você não foi kickado nem teleportado.")
			return
		end
		local tPos = getSafeTemplePos(owner)
		owner:teleportTo(tPos)
		tPos:sendMagicEffect(CONST_ME_POFF)
		owner:sendTextMessage(MESSAGE_EVENT_ADVANCE, "[Prova da Ascensão] Tempo esgotado na arena (derrota)! Você foi enviado ao templo e precisará pedir um novo Cristal da Provação a Archon Aurelius.")
	end
end

function SuperPromotions.onUseCrystal(player, item)
	if not player or not item or item:getActionId() ~= SuperPromotions.config.crystalActionId then
		return false
	end
	if not SuperPromotions.isQuestItemOwnedBy(player, item) then
		player:sendCancelMessage("Este Cristal da Provação está vinculado a outro personagem.")
		return true
	end
	local st = SuperPromotions.config.storages
	if SuperPromotions.isSuperPromoted(player) or player:getStorageValue(st.stage) == 3 then
		player:sendCancelMessage("Você já concluiu sua Ascensão definitiva.")
		return true
	end
	if player:getLevel() < SuperPromotions.config.requiredLevel then
		player:sendCancelMessage("Você precisa de Nível " .. SuperPromotions.config.requiredLevel .. "+ para despertar este cristal.")
		return true
	end
	if player:getStorageValue(st.sentinelKilled) == 1 then
		player:sendCancelMessage("Você já venceu o desafio da arena. Fale com Archon Aurelius no terraço sul de Thais (32342, 32269, 6)!")
		return true
	end
	if player:getStorageValue(st.kills) < SuperPromotions.config.requiredKills then
		player:sendCancelMessage("Complete primeiro os " .. SuperPromotions.config.requiredKills .. " abates da Prova dos Ecos.")
		return true
	end
	if player:getStorageValue(st.inArena) == 1 or isPositionInArenaRegion(player:getPosition()) then
		player:sendCancelMessage("Você já está dentro da Arena da Ascensão!")
		return true
	end
	if player:isPzLocked() then
		player:sendCancelMessage("Aguarde seu PZ Lock encerrar antes de entrar na Arena da Ascensão.")
		return true
	end

	local vocId = player:getVocation():getId()
	local trial = SuperPromotions.CLASS_TRIALS[vocId]
	if not trial then
		player:sendCancelMessage("É necessário possuir uma promoção tradicional (Master Sorcerer, Elder Druid, Royal Paladin ou Elite Knight).")
		return true
	end

	local guid = player:getGuid()
	releaseArenasOwnedBy(guid)

	local slotIdx = allocateArenaSlot()
	if not slotIdx then
		player:sendCancelMessage("Todas as instâncias da arena estão ocupadas no momento. Tente novamente em instantes.")
		return true
	end

	local origin = buildArenaSlot(slotIdx, vocId)
	if not origin then
		releaseArenaSlot(slotIdx)
		player:sendCancelMessage("Não foi possível preparar sua arena instanciada.")
		return true
	end

	local playerSpawn = Position(origin.x, origin.y + math.max(3, trial.radius - 2), origin.z)
	local bossSpawn = Position(origin.x, origin.y - math.max(3, trial.radius - 3), origin.z)
	local boss = Game.createMonster(trial.bossName, bossSpawn, true, false)
	if not boss then
		releaseArenaSlot(slotIdx)
		player:sendCancelMessage("Falha ao invocar o guardião da arena (" .. trial.bossName .. ").")
		return true
	end

	-- Salva posicao de retorno e consome o Cristal da Provacao ao entrar
	local retPos = player:getPosition()
	player:setStorageValue(st.returnX, retPos.x)
	player:setStorageValue(st.returnY, retPos.y)
	player:setStorageValue(st.returnZ, retPos.z)
	player:setStorageValue(st.inArena, 1)
	player:setStorageValue(st.arenaSlot, slotIdx)
	player:setStorageValue(st.trialFailed, -1)

	item:remove(1)

	local now = os.time()
	local deadline = now + SuperPromotions.ARENA_CONFIG.durationSec
	local bid = boss:getId()
	SuperPromotions.activeSentinels[bid] = { ownerGuid = guid, slotIdx = slotIdx, expiresAt = deadline }
	SuperPromotions.activeArenas[slotIdx] = {
		ownerGuid = guid,
		ownerId = player:getId(),
		bossId = bid,
		vocId = vocId,
		deadline = deadline
	}

	retPos:sendMagicEffect(CONST_ME_TELEPORT)
	player:teleportTo(playerSpawn)
	playerSpawn:sendMagicEffect(CONST_ME_HOLYAREA)
	bossSpawn:sendMagicEffect(CONST_ME_TELEPORT)
	boss:say("Bem-vindo à " .. trial.arenaName .. ", " .. player:getName() .. "! Prove o valor da sua classe!", TALKTYPE_MONSTER_YELL)
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format(
		"[%s - Instância #%d] Enfrente %s (5 min)! Vitória = Selo da Ascensão e retorno automático. Morte ou desconexão = derrota (será necessário pedir outro cristal ao NPC).",
		trial.arenaName, slotIdx, trial.bossName
	))
	return true
end

function SuperPromotions.onKill(player, target)
	if not player or not target or not target:isMonster() then
		return
	end
	local st = SuperPromotions.config.storages
	local tName = target:getName():lower()

	-- 1) Abate do boss da Arena da Ascensao
	if SuperPromotions.TRIAL_BOSS_NAMES[tName] then
		local tid = target:getId()
		local ownerInfo = SuperPromotions.activeSentinels[tid]
		SuperPromotions.activeSentinels[tid] = nil

		local slotIdx = ownerInfo and ownerInfo.slotIdx or getArenaSlotFromPos(target:getPosition())
		local recipient = player
		if ownerInfo and ownerInfo.ownerGuid then
			recipient = nil
			for _, online in ipairs(Game.getPlayers()) do
				if online:getGuid() == ownerInfo.ownerGuid then
					recipient = online
					break
				end
			end
		end

		if slotIdx and SuperPromotions.activeArenas[slotIdx] then
			SuperPromotions.activeArenas[slotIdx].bossId = nil
		end

		if recipient and recipient:getStorageValue(st.stage) >= 1 and recipient:getStorageValue(st.sentinelKilled) ~= 1 then
			recipient:setStorageValue(st.sentinelKilled, 1)
			recipient:setStorageValue(st.stage, 2)
			recipient:setStorageValue(st.inArena, -1)
			recipient:setStorageValue(st.trialFailed, -1)
			local crystal = SuperPromotions.findQuestItem(recipient, SuperPromotions.config.crystalItemId, SuperPromotions.config.crystalActionId)
			if crystal then
				crystal:remove(1)
			end
			if recipient:getStorageValue(st.kills) < SuperPromotions.config.requiredKills then
				recipient:setStorageValue(st.kills, SuperPromotions.config.requiredKills)
			end
			SuperPromotions.giveAscensionSeal(recipient)
			if recipient.addAchievement then
				recipient:addAchievement("Ascension Challenger")
			end
			recipient:getPosition():sendMagicEffect(CONST_ME_FIREWORK_YELLOW)
			recipient:sendTextMessage(MESSAGE_EVENT_ADVANCE, "[Super Promoção] Vitória! Você conquistou o Selo da Ascensão e será teleportado de volta em 2 segundos!")
			addEvent(teleportPlayerAfterVictory, 2500, recipient:getId(), slotIdx)
		elseif slotIdx then
			releaseArenaSlot(slotIdx)
		end
		return
	end

	-- 2) Contagem da Prova dos Ecos (20 criaturas)
	if player:getStorageValue(st.stage) == 1 and SuperPromotions.TRIAL_MONSTERS[tName] then
		local kills = math.max(0, player:getStorageValue(st.kills))
		if kills < SuperPromotions.config.requiredKills then
			kills = kills + 1
			player:setStorageValue(st.kills, kills)
			if kills >= SuperPromotions.config.requiredKills then
				player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "[Prova dos Ecos] 20/20 concluído! Volte a Archon Aurelius no terraço sul de Thais (32342, 32269, 6) para receber o Cristal da Provação (ou use-o se já o possuir).")
				player:getPosition():sendMagicEffect(CONST_ME_MAGIC_BLUE)
			else
				player:sendTextMessage(MESSAGE_STATUS_CONSOLE_ORANGE, string.format("[Prova dos Ecos] Progresso: %d/%d criaturas primordiais abatidas.", kills, SuperPromotions.config.requiredKills))
			end
		end
	end
	if SuperPromotions.handleAffinityKill then
		SuperPromotions.handleAffinityKill(player, target)
	end
end

SuperPromotions.clientHasUi = SuperPromotions.clientHasUi or {}

function SuperPromotions.sendSelectionUiPacket(player)
	if not player or not player:isPlayer() or not player.sendExtendedOpcode then
		return false
	end
	local vocId = player:getVocation():getId()
	local branches = SuperPromotions.BRANCHES[vocId]
	if not branches then
		return false
	end
	local payload = string.format(
		'{"action":"open_selection","vocId":%d,"branches":[%d,%d]}',
		vocId, branches[1], branches[2]
	)
	return player:sendExtendedOpcode(SuperPromotions.config.opcode, payload)
end

function SuperPromotions.onUseSeal(player, item)
	if not player or not item or item:getActionId() ~= SuperPromotions.config.sealActionId then
		return false
	end
	if not SuperPromotions.isQuestItemOwnedBy(player, item) then
		player:sendCancelMessage("Este Selo da Ascensão está vinculado a outro personagem.")
		return true
	end
	local st = SuperPromotions.config.storages
	if SuperPromotions.isSuperPromoted(player) or player:getStorageValue(st.stage) == 3 then
		player:sendCancelMessage("Você já concluiu sua Ascensão definitiva.")
		return true
	end
	local pos = player:getPosition()
	local npcPos = SuperPromotions.config.npcPos
	if not pos or pos.z ~= npcPos.z or pos:getDistance(npcPos) > 6 then
		player:sendTextMessage(MESSAGE_STATUS_CONSOLE_ORANGE, "Leve o Selo da Ascensão até Archon Aurelius no terraço sul de Thais (32342, 32269, 6) e fale {choose} (ou use o selo perto dele) para escolher sua Super Classe.")
		return true
	end
	SuperPromotions.openSelectionModal(player)
	return true
end

function SuperPromotions.openSelectionModal(player)
	if not player then
		return false
	end
	local vocId = player:getVocation():getId()
	local branches = SuperPromotions.BRANCHES[vocId]
	if not branches then
		player:sendCancelMessage("Sua vocação atual não possui ramificações de Super Promoção.")
		return false
	end

	if player:isUsingOtClient() and SuperPromotions.clientHasUi[player:getId()] then
		if SuperPromotions.sendSelectionUiPacket(player) then
			return true
		end
	end

	local title = "Super Promoção - Escolha seu Caminho"
	local body = table.concat({
		"Você provou seu valor no Limiar da Ascensão!",
		"Selecione uma das 2 evoluções exclusivas da sua linhagem:",
		"",
		"ATENÇÃO: A decisão é PERMANENTE e IRREVERSÍVEL!"
	}, "\n")

	local window = ModalWindow(SuperPromotions.config.modalSelectId, title, body)
	for i = 1, #branches do
		local c = SuperPromotions.CLASSES[branches[i]]
		window:addChoice(c.id, string.format("%s [%s] - %s", c.name, c.archetype, c.shortDesc))
	end
	window:addButton(SuperPromotions.config.buttons.select, "Avançar")
	window:setDefaultEnterButton(SuperPromotions.config.buttons.select)
	window:addButton(SuperPromotions.config.buttons.cancel, "Cancelar")
	window:setDefaultEscapeButton(SuperPromotions.config.buttons.cancel)
	window:sendToPlayer(player)
	return true
end

function SuperPromotions.openConfirmModal(player, chosenVocId)
	local c = SuperPromotions.CLASSES[chosenVocId]
	if not c then
		return false
	end
	player:setStorageValue(SuperPromotions.config.storages.pendingChoice, chosenVocId)

	local body = table.concat({
		"Você está prestes a jurar fidelidade eterna ao caminho:",
		"",
		">> " .. c.name .. " (" .. c.archetype .. ")",
		c.shortDesc,
		"",
		"Novas Spells Exclusivas:",
		"- " .. c.spells[1],
		"- " .. c.spells[2],
		"",
		"AVISO: Esta escolha é DEFINITIVA e não pode ser desfeita.",
		"Deseja selar sua Super Promoção agora?"
	}, "\n")

	local window = ModalWindow(SuperPromotions.config.modalConfirmId, "Confirmação Irreversível", body)
	window:addButton(SuperPromotions.config.buttons.confirm, "Confirmar")
	window:setDefaultEnterButton(SuperPromotions.config.buttons.confirm)
	window:addButton(SuperPromotions.config.buttons.back, "Voltar")
	window:setDefaultEscapeButton(SuperPromotions.config.buttons.back)
	window:sendToPlayer(player)
	return true
end

SuperPromotions.discoveryCache = SuperPromotions.discoveryCache or {}
SuperPromotions.discoveryCacheState = SuperPromotions.discoveryCacheState or {}

function SuperPromotions.ensureAccountDiscoveriesLoaded(accountId)
	accountId = tonumber(accountId) or 0
	if accountId <= 0 then
		return nil
	end
	local cache = SuperPromotions.discoveryCache[accountId]
	if not cache then
		cache = {}
		SuperPromotions.discoveryCache[accountId] = cache
	end
	local state = SuperPromotions.discoveryCacheState[accountId]
	if state == "loading" or state == "ready" then
		return cache
	end
	SuperPromotions.discoveryCacheState[accountId] = "loading"
	if db and db.asyncStoreQuery then
		local q = string.format(
			"SELECT `item_id`, `vocation_id` FROM `super_promo_discoveries` WHERE `account_id` = %d;",
			accountId
		)
		db.asyncStoreQuery(q, function(resId)
			if SuperPromotions.discoveryCacheState[accountId] == nil then
				if resId and resId ~= false then
					result.free(resId)
				end
				return
			end
			local targetCache = SuperPromotions.discoveryCache[accountId]
			if not targetCache then
				targetCache = {}
				SuperPromotions.discoveryCache[accountId] = targetCache
			end
			if resId and resId ~= false then
				repeat
					local iid = result.getNumber(resId, "item_id")
					local vid = result.getNumber(resId, "vocation_id")
					if iid and vid and iid > 0 and vid > 0 then
						targetCache[iid .. ":" .. vid] = true
					end
				until not result.next(resId)
				result.free(resId)
			end
			SuperPromotions.discoveryCacheState[accountId] = "ready"
		end)
	else
		SuperPromotions.discoveryCacheState[accountId] = "ready"
	end
	return cache
end

function SuperPromotions.recordAffinityDiscovery(player, canonicalItemId, vocId, powerName)
	if not player or not player:isPlayer() then
		return false
	end
	local accId = player.getAccountId and player:getAccountId() or 0
	if not accId or accId <= 0 then
		return false
	end
	canonicalItemId = tonumber(canonicalItemId) or 0
	vocId = tonumber(vocId) or 0
	if canonicalItemId <= 0 or vocId <= 0 then
		return false
	end
	local wasReady = (SuperPromotions.discoveryCacheState[accId] == "ready")
	local cache = SuperPromotions.ensureAccountDiscoveriesLoaded(accId)
	if not cache then
		return false
	end
	local key = canonicalItemId .. ":" .. vocId
	if cache[key] then
		return false
	end
	cache[key] = true
	if db and db.asyncQuery then
		db.asyncQuery(string.format(
			"INSERT IGNORE INTO `super_promo_discoveries` (`account_id`, `item_id`, `vocation_id`, `discovered_at`) VALUES (%d, %d, %d, %d);",
			accId, canonicalItemId, vocId, os.time()
		))
	end
	if wasReady then
		player:sendTextMessage(MESSAGE_STATUS_CONSOLE_ORANGE, string.format(
			"[Codex da Ascensão] Poder oculto '%s' descoberto e salvo em sua conta!",
			tostring(powerName or "Desconhecido")
		))
	end
	return true
end

function SuperPromotions.completeAscension(player, chosenVocId)
	if not player then
		return false
	end
	local st = SuperPromotions.config.storages
	local currentVocId = player:getVocation():getId()
	local branches = SuperPromotions.BRANCHES[currentVocId]
	if not branches or (chosenVocId ~= branches[1] and chosenVocId ~= branches[2]) then
		player:sendCancelMessage("Escolha inválida para sua vocação atual.")
		return false
	end
	if player:getLevel() < SuperPromotions.config.requiredLevel then
		player:sendCancelMessage("É necessário Nível " .. SuperPromotions.config.requiredLevel .. "+.")
		return false
	end

	local seal = SuperPromotions.findQuestItem(player, SuperPromotions.config.sealItemId, SuperPromotions.config.sealActionId)
	if not seal then
		player:sendCancelMessage("Você precisa estar portando o Selo da Ascensão na mochila.")
		return false
	end

	local newVoc = Vocation(chosenVocId)
	if not newVoc then
		return false
	end

	seal:remove(1)
	local strayCrystal = SuperPromotions.findQuestItem(player, SuperPromotions.config.crystalItemId, SuperPromotions.config.crystalActionId)
	if strayCrystal then
		strayCrystal:remove(strayCrystal:getCount())
	end
	player:setVocation(newVoc)
	player:setStorageValue(st.stage, 3)
	player:setStorageValue(st.chosenVoc, chosenVocId)
	player:setStorageValue(st.pendingChoice, -1)

	local pos = player:getPosition()
	pos:sendMagicEffect(CONST_ME_HOLYAREA)
	pos:sendMagicEffect(CONST_ME_FIREWORK_YELLOW)

	local classInfo = SuperPromotions.CLASSES[chosenVocId]
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE,
		string.format("ASCENSÃO CONCLUÍDA! Você agora é um %s (%s)! Suas novas spells e Afinidades Ocultas nos equipamentos foram despertadas.",
			classInfo.name, classInfo.archetype))
	Game.broadcastMessage(string.format("[Super Promoção] %s alcançou o ápice de sua linhagem e ascendeu para %s!", player:getName(), classInfo.name), MESSAGE_EVENT_ADVANCE)

	if player.addAchievement then
		player:addAchievement("Ascension Challenger")
		player:addAchievement("Ascended Sovereign")
	end
	SuperPromotions.ensureAccountDiscoveriesLoaded(player:getAccountId())
	if SuperPromotions.syncAffinity then
		SuperPromotions.syncAffinity(player)
	end
	if SuperPromotions.syncClientVocation then
		SuperPromotions.syncClientVocation(player)
	end
	player:save()
	return true
end

function SuperPromotions.onModalWindow(player, modalWindowId, buttonId, choiceId)
	if modalWindowId == SuperPromotions.config.modalSelectId then
		if buttonId == SuperPromotions.config.buttons.select and choiceId and SuperPromotions.CLASSES[choiceId] then
			SuperPromotions.openConfirmModal(player, choiceId)
		end
		return true
	elseif modalWindowId == SuperPromotions.config.modalConfirmId then
		if buttonId == SuperPromotions.config.buttons.confirm then
			local chosenVocId = player:getStorageValue(SuperPromotions.config.storages.pendingChoice)
			SuperPromotions.completeAscension(player, chosenVocId)
		elseif buttonId == SuperPromotions.config.buttons.back then
			SuperPromotions.openSelectionModal(player)
		end
		return true
	end
	return false
end

local function jsonEscape(str)
	return tostring(str or ""):gsub("\\", "\\\\"):gsub('"', '\\"')
end

function SuperPromotions.syncClientVocation(player)
	if not player or not player:isPlayer() or not player.sendExtendedOpcode then
		return false
	end
	if not player:isUsingOtClient() then
		return false
	end
	local voc = player:getVocation()
	local vocId = voc and voc:getId() or 0
	local classInfo = SuperPromotions.CLASSES[vocId]
	local payload = string.format(
		'{"action":"sync","vocationId":%d,"superId":%d,"name":"%s"}',
		vocId,
		classInfo and vocId or 0,
		jsonEscape(classInfo and classInfo.name or (voc and voc:getName() or ""))
	)
	return player:sendExtendedOpcode(SuperPromotions.config.opcode, payload)
end

local function delayedClientSync(playerId)
	local player = Player(playerId)
	if player then
		SuperPromotions.syncClientVocation(player)
	end
end

SuperPromotions.hudChunkSeq = SuperPromotions.hudChunkSeq or 0
local HUD_CHUNK_SIZE = 3800

local function hudJsonEscape(str)
	str = tostring(str or "")
	local out = {}
	for i = 1, #str do
		local b = str:byte(i)
		if b == 92 then
			out[#out + 1] = "\\\\"
		elseif b == 34 then
			out[#out + 1] = '\\"'
		elseif b == 10 then
			out[#out + 1] = "\\n"
		elseif b == 13 then
			out[#out + 1] = "\\r"
		elseif b == 9 then
			out[#out + 1] = "\\t"
		elseif b < 32 then
			-- ignorar caracteres de controle
		elseif b >= 128 then
			out[#out + 1] = string.format("\\u%04x", b)
		else
			out[#out + 1] = string.char(b)
		end
	end
	return '"' .. table.concat(out) .. '"'
end

local function hudJsonEncode(val)
	local t = type(val)
	if t == "nil" then
		return "null"
	elseif t == "boolean" then
		return val and "true" or "false"
	elseif t == "number" then
		if val ~= val or val == math.huge or val == -math.huge then
			return "0"
		end
		return tostring(math.floor(val) == val and math.floor(val) or val)
	elseif t == "string" then
		return hudJsonEscape(val)
	elseif t == "table" then
		local isArray = true
		local maxIdx = 0
		for k, _ in pairs(val) do
			if type(k) ~= "number" or k < 1 or math.floor(k) ~= k then
				isArray = false
				break
			end
			if k > maxIdx then
				maxIdx = k
			end
		end
		if isArray and maxIdx > 0 then
			local parts = {}
			for i = 1, maxIdx do
				parts[i] = hudJsonEncode(val[i])
			end
			return "[" .. table.concat(parts, ",") .. "]"
		else
			local parts = {}
			for k, v in pairs(val) do
				if v ~= nil then
					parts[#parts + 1] = hudJsonEscape(tostring(k)) .. ":" .. hudJsonEncode(v)
				end
			end
			return "{" .. table.concat(parts, ",") .. "}"
		end
	end
	return "null"
end

local function sendHudOpcode(player, tbl)
	if not player or not player:isPlayer() or not player.sendExtendedOpcode then
		return false
	end
	if not player:isUsingOtClient() then
		return false
	end
	local payload = hudJsonEncode(tbl)
	local opcode = SuperPromotions.config.affinityHudOpcode
	if #payload <= HUD_CHUNK_SIZE then
		return player:sendExtendedOpcode(opcode, payload)
	end
	SuperPromotions.hudChunkSeq = (SuperPromotions.hudChunkSeq % 1000000) + 1
	local seq = SuperPromotions.hudChunkSeq
	local total = math.ceil(#payload / HUD_CHUNK_SIZE)
	for idx = 1, total do
		local s = (idx - 1) * HUD_CHUNK_SIZE + 1
		local e = math.min(idx * HUD_CHUNK_SIZE, #payload)
		local frame = string.format("C|%d|%d|%d|%s", seq, idx, total, payload:sub(s, e))
		if not player:sendExtendedOpcode(opcode, frame) then
			return false
		end
	end
	return true
end

function SuperPromotions.sendAffinityHudReset(player)
	if not player or not player:isPlayer() or not player:isUsingOtClient() then
		return false
	end
	return sendHudOpcode(player, { t = "s", super = false })
end

function SuperPromotions.sendAffinityHudClear(player)
	if not player or not SuperPromotions.isSuperPromoted(player) then
		return false
	end
	return sendHudOpcode(player, { t = "clear" })
end

local function sendAffinityHudBuff(player, evt)
	if not player or not SuperPromotions.isSuperPromoted(player) or type(evt) ~= "table" then
		return false
	end
	local payload = {
		t = "b",
		k = evt.k,
		name = evt.name,
		info = evt.info or "",
		dur = math.max(0, math.floor(tonumber(evt.dur) or 0)),
		cat = evt.cat or "proc"
	}
	if evt.rem ~= nil then payload.rem = math.max(0, math.floor(tonumber(evt.rem) or 0)) end
	if evt.stacks and evt.stacks > 0 then payload.stacks = evt.stacks end
	if evt.maxStacks and evt.maxStacks > 0 then payload.maxStacks = evt.maxStacks end
	if evt.val ~= nil then payload.val = math.max(0, math.floor(tonumber(evt.val) or 0)) end
	return sendHudOpcode(player, payload)
end

local function sendAffinityHudUpdate(player, evt)
	if not player or not SuperPromotions.isSuperPromoted(player) or type(evt) ~= "table" then
		return false
	end
	local payload = {
		t = "u",
		k = evt.k,
		val = evt.val,
		info = evt.info,
		rem = evt.rem
	}
	return sendHudOpcode(player, payload)
end

local function parseOpcodeBuffer(buffer)
	local out = {}
	if type(buffer) ~= "string" or #buffer == 0 then
		return out
	end
	if json and type(json.decode) == "function" then
		local ok, decoded = pcall(json.decode, buffer)
		if ok and type(decoded) == "table" then
			return decoded
		end
	end
	for k, v in buffer:gmatch('"([%w_]+)"%s*:%s*"([^"]*)"') do
		out[k] = v
	end
	for k, v in buffer:gmatch('"([%w_]+)"%s*:%s*(%-?%d+)') do
		out[k] = tonumber(v)
	end
	for k, v in buffer:gmatch('"([%w_]+)"%s*:%s*(true|false)') do
		out[k] = (v == "true")
	end
	-- Fallback match for Lua gmatch without alternation
	if buffer:find('"hasUi"%s*:%s*true') then
		out.hasUi = true
	end
	return out
end

function SuperPromotions.onExtendedOpcode(player, opcode, buffer)
	if not player or opcode ~= SuperPromotions.config.opcode then
		return true
	end
	local req = parseOpcodeBuffer(buffer)
	if req.hasUi == true then
		SuperPromotions.clientHasUi[player:getId()] = true
	end

	if req.action == "fallback_modal" then
		SuperPromotions.clientHasUi[player:getId()] = nil
		if player:getStorageValue(SuperPromotions.config.storages.sentinelKilled) == 1 or player:getStorageValue(SuperPromotions.config.storages.stage) == 2 then
			SuperPromotions.openSelectionModal(player)
		end
		return true
	elseif req.action == "choose" then
		local chosenVocId = tonumber(req.vocId)
		local pos = player:getPosition()
		local npcPos = SuperPromotions.config.npcPos
		if not pos or pos.z ~= npcPos.z or pos:getDistance(npcPos) > 6 then
			player:sendCancelMessage("Aproxime-se de Archon Aurelius em Thais para concluir sua Ascensão.")
			return true
		end
		if chosenVocId then
			SuperPromotions.completeAscension(player, chosenVocId)
		end
		return true
	end

	SuperPromotions.syncClientVocation(player)
	return true
end

function SuperPromotions.onLogin(player)
	if not player or not player:isPlayer() then
		return
	end
	local st = SuperPromotions.config.storages
	local inArena = player:getStorageValue(st.inArena) == 1
	local insideRegion = isPositionInArenaRegion(player:getPosition())
	local killed = player:getStorageValue(st.sentinelKilled) == 1
	local isStaff = SuperPromotions.isArenaStaff(player)

	if inArena or (insideRegion and not killed) then
		-- Desconexao/reconexao durante o duelo conta como derrota (Staff nunca e kickada)
		releaseArenasOwnedBy(player:getGuid())
		player:setStorageValue(st.inArena, -1)
		player:setStorageValue(st.arenaSlot, -1)
		player:setStorageValue(st.trialFailed, -1)
		clearSavedReturnPos(player)
		if not isStaff then
			local tPos = getSafeTemplePos(player)
			player:teleportTo(tPos)
			tPos:sendMagicEffect(CONST_ME_POFF)
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "[Prova da Ascensão] Você desconectou durante a luta na arena (considerado derrota). Retorne a Archon Aurelius em Thais (32342, 32269, 6) e peça um novo {crystal} para tentar novamente.")
		end
	elseif insideRegion and killed then
		-- Saiu antes do teleporte automatico de vitoria
		releaseArenasOwnedBy(player:getGuid())
		local dest = getSavedReturnPos(player)
		clearSavedReturnPos(player)
		player:setStorageValue(st.inArena, -1)
		player:setStorageValue(st.arenaSlot, -1)
		if not isStaff then
			player:teleportTo(dest)
			dest:sendMagicEffect(CONST_ME_TELEPORT)
		end
	elseif player:getStorageValue(st.trialFailed) == 1 then
		player:setStorageValue(st.trialFailed, -1)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "[Prova da Ascensão] Você foi derrotado na arena e retornou ao templo. Fale com Archon Aurelius em Thais (32342, 32269, 6) e peça um novo {crystal} para tentar novamente.")
	end

	-- Sincronizacao do Quest Log & Achievements (inclui progresso retroativo)
	local curStage = player:getStorageValue(st.stage)
	if SuperPromotions.isSuperPromoted(player) then
		if curStage < 3 then
			player:setStorageValue(st.stage, 3)
			curStage = 3
		end
		if player:getStorageValue(st.kills) < SuperPromotions.config.requiredKills then
			player:setStorageValue(st.kills, SuperPromotions.config.requiredKills)
		end
		if player:getStorageValue(st.sentinelKilled) ~= 1 then
			player:setStorageValue(st.sentinelKilled, 1)
			killed = true
		end
		if player:getStorageValue(st.chosenVoc) < 11 then
			player:setStorageValue(st.chosenVoc, player:getVocation():getId())
		end
	elseif curStage >= 1 and player:getStorageValue(st.sentinelKilled) < 0 then
		player:setStorageValue(st.sentinelKilled, (curStage >= 2) and 1 or 0)
	end

	if player.addAchievement then
		if killed or curStage >= 2 or SuperPromotions.isSuperPromoted(player) then
			player:addAchievement("Ascension Challenger")
		end
		if SuperPromotions.isSuperPromoted(player) or curStage >= 3 then
			player:addAchievement("Ascended Sovereign")
		end
	end

	if SuperPromotions.isSuperPromoted(player) then
		SuperPromotions.ensureAccountDiscoveriesLoaded(player:getAccountId())
	end
	if SuperPromotions.sanitizePlayerQuestItems then
		SuperPromotions.sanitizePlayerQuestItems(player)
	end
	if SuperPromotions.syncAffinity then
		SuperPromotions.syncAffinity(player)
	end
	if player and player:isUsingOtClient() then
		SuperPromotions.syncClientVocation(player)
		addEvent(delayedClientSync, 400, player:getId())
		if SuperPromotions.isSuperPromoted(player) then
			addEvent(function(pid)
				local p = Player(pid)
				if p and SuperPromotions.isSuperPromoted(p) then
					SuperPromotions.syncAffinity(p, true)
				end
			end, 450, player:getId())
		end
	end
end

function SuperPromotions.ensureDiscoveryTable()
	if not db or not db.query then
		return
	end
	db.query([[
		CREATE TABLE IF NOT EXISTS `super_promo_discoveries` (
			`account_id` INT(11) NOT NULL,
			`item_id` INT(11) UNSIGNED NOT NULL,
			`vocation_id` TINYINT(3) UNSIGNED NOT NULL,
			`discovered_at` INT(11) UNSIGNED NOT NULL,
			PRIMARY KEY (`account_id`, `item_id`, `vocation_id`),
			KEY `idx_spd_acc_voc` (`account_id`, `vocation_id`),
			CONSTRAINT `fk_spd_account` FOREIGN KEY (`account_id`) REFERENCES `accounts` (`id`) ON DELETE CASCADE
		) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
	]])
end

function SuperPromotions.onStartup()
	SuperPromotions.ensureDiscoveryTable()
	local pos = SuperPromotions.config.npcPos
	local existing = false
	local specs = Game.getSpectators(pos, false, false, 3, 3, 3, 3)
	if specs then
		for i = 1, #specs do
			local c = specs[i]
			if c:isNpc() and c:getName() == SuperPromotions.config.npcName then
				existing = true
				break
			end
		end
	end
	if not existing then
		local npc = Game.createNpc(SuperPromotions.config.npcName, pos, false, true)
		if npc then
			npc:setMasterPos(pos)
			print("[SuperPromotions] NPC Archon Aurelius posicionado em Thais (" .. pos.x .. ", " .. pos.y .. ", " .. pos.z .. ").")
		else
			print("[SuperPromotions] AVISO: Falha ao criar NPC Archon Aurelius.")
		end
	end
end

function SuperPromotions.onGlobalTick()
	local now = os.time()
	for slotIdx, info in pairs(SuperPromotions.activeArenas) do
		if info.deadline and now >= info.deadline then
			handleArenaTimeout(slotIdx)
		else
			local origin = getArenaSlotOrigin(slotIdx)
			local maxR = SuperPromotions.ARENA_CONFIG.maxRadius
			local specs = Game.getSpectators(origin, false, true, maxR, maxR, maxR, maxR)
			if specs then
				for i = 1, #specs do
					local sp = specs[i]
					if sp and sp:isPlayer() and sp:getGuid() ~= info.ownerGuid and not SuperPromotions.isArenaStaff(sp) then
						local tPos = getSafeTemplePos(sp)
						sp:teleportTo(tPos)
						sp:sendCancelMessage("Esta instância da Arena da Ascensão pertence a outro jogador.")
					end
				end
			end
		end
	end
	if SuperPromotions.syncAllOnline then
		SuperPromotions.syncAllOnline()
	end
	if SuperPromotions.onAffinityTick then
		SuperPromotions.onAffinityTick()
	end
end
-- ============================================================================
-- FASE 3: PASSIVAS DE CLASSE & SISTEMA SECRETO DE AFINIDADE OCULTA DE ITENS
-- ============================================================================

SuperPromotions.AFFINITY_COND_ATTR = 900000
SuperPromotions.AFFINITY_COND_HASTE = 900001
SuperPromotions.AFFINITY_COND_REGEN = 900002
SuperPromotions.AFFINITY_COND_TEMP_HASTE = 900010
SuperPromotions.AFFINITY_COND_TEMP_ATTR = 900011

SuperPromotions.CAPS = {
	mlMax = 14,
	skillMax = 18,
	maxHpMax = 1500,
	maxManaMax = 1500,
	hpRegenMax = 120,
	manaRegenMax = 150,
	soulRegenMax = 3,
	reductionEquipMax = 24,
	reductionTotalMax = 34,
	lowHpDefMax = 14,
	boxDefMax = 10,
	manaShieldEffMax = 25,
	elemResMax = 12,
	dodgeMax = 12,
	reflectMax = 14,
	reflectTotalMax = 18,
	armorPenMax = 35,
	bagWeightMax = 40,
	potionAmpMax = 35,
	critChanceMax = 15,
	critDamageMax = 30,
	lifeLeechMax = 8,
	manaLeechMax = 8,
	siphonManaMax = 6,
	executeMax = 18,
	elementalMax = 22,
	healAmpMax = 22,
	holyProcMax = 10,
	speedMax = 60,
	dotAmpMax = 16,
	ccAmpMax = 15,
	highManaDmgMax = 14,
	lowHpOffMax = 16,
	sniperMax = 14,
	closeRangeMax = 12,
	berserkTakenMax = 12,
	barrierMaxPct = 15,
	barrierHardCap = 750
}

SuperPromotions.activeSignatures = SuperPromotions.activeSignatures or {}
SuperPromotions.playerStats = SuperPromotions.playerStats or {}
SuperPromotions.combatState = SuperPromotions.combatState or {}
SuperPromotions.lastStandCds = SuperPromotions.lastStandCds or {}
SuperPromotions.reflectGuard = false
SuperPromotions.procGuard = false
SuperPromotions.procCooldowns = SuperPromotions.procCooldowns or {}
SuperPromotions.dodgeCooldowns = SuperPromotions.dodgeCooldowns or {}
SuperPromotions.activeMarks = SuperPromotions.activeMarks or {}

-- Passivas inatas permanentes de cada Super Classe
SuperPromotions.CLASS_PASSIVES = {
	[11] = { firePct = 7, energyPct = 3 },                                        -- Inferno Sorcerer
	[12] = { deathPct = 6, energyPct = 4, siphonManaPct = 3, manaShieldEffPct = 12 }, -- Void Sorcerer
	[13] = { healAmpPct = 12, earthPct = 8, dotAmpPct = 15 },                     -- Terra Druid
	[14] = { icePct = 8, speed = 10, ccAmpPct = 7 },                              -- Frost Druid
	[15] = { holyProcPct = 7, holyPct = 5 },                                      -- Holy Paladin
	[16] = { reductionPct = 8, healAmpPct = 10 },                                 -- Iron Paladin
	[17] = { executePct = 10, lifeLeech = 4 },                                    -- Blood Knight
	[18] = { reductionPct = 10, reflectPct = 5 }                                  -- Templar Knight
}

-- Tabela modular centralizada de Afinidade Oculta (525 itens equipaveis, paridade 112 por Super Classe).
-- Cada item libera um poder unico e balanceado para uma ou mais super classes, visivel no onLook para Super Promovidos.
SuperPromotions.AFFINITY_ITEMS = {
	-- === WANDS & RODS ===
	[30692] = { -- Wand of Destruction
		[11] = {
			power = "Forja da Supernova",
			desc = "[Passivo] +2 ML, +5% Dano Fogo | [Ao acertar] +1 carga (máx. 4, dura 6.5s, mín. 0.8s/carga); na 4ª explode Fogo 3x3 (130 + 1.6x ML no alvo; 75% em até 3 monstros adjacentes; 50% PvP) (Recarga: 4.5s)",
			stats = { ml = 2, firePct = 5 },
			mechanics = {
				{ kind = "charge", id = "i30692_v11_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 4500, climaxType = "area_burst", baseDmg = 130, scaleStat = "ml", scaleMult = 1.6, dmgType = COMBAT_FIREDAMAGE, effect = CONST_ME_FIREAREA }
			}
		},
		[12] = {
			power = "Singularidade Destruidora",
			desc = "[Passivo] +2 ML, +5% Dano Death | [Ao acertar: 22% chance] Eco após 160ms de 42% do golpe em Death (máx. 480; 50% PvP; Recarga: 2.4s)",
			stats = { ml = 2, deathPct = 5 },
			mechanics = {
				{ kind = "echo_strike", id = "i30692_v12_echo", chance = 22, pctOfHit = 0.42, maxDmg = 480, delayMs = 160, icdMs = 2400, dmgType = COMBAT_DEATHDAMAGE, effect = CONST_ME_MORTAREA, distEffect = CONST_ANI_DEATH }
			}
		}
	},
	[18409] = { -- Wand of Everblazing
		[11] = {
			power = "Labareda Perpétua",
			desc = "[Passivo] +1 ML | [Ao acertar Fogo/Físico: 18% chance] Queimadura de 75/s por 3s (50% PvP; Recarga: 1.6s) | [Ao acertar alvo sob Queimadura] Dano extra Fogo (26% do golpe + 55, máx. 430; 50% PvP; Recarga: 1.8s)",
			stats = { ml = 1, burnChance = 18, burnDmg = 75 },
			mechanics = {
				{ kind = "cond_exploit", id = "i18409_v11_exp", requires = "fire", pctOfHit = 0.26, baseBonus = 55, maxDmg = 430, icdMs = 1800, dmgType = COMBAT_FIREDAMAGE, effect = CONST_ME_HITBYFIRE }
			}
		}
	},
	[18390] = { -- Wand of Defiance
		[11] = {
			power = "Centelha Rebelde",
			desc = "[Passivo] +1 ML, +5% Dano Energia | [Mana >=70%] +6% Dano | [Ao acertar Energia/Físico: 14% chance] Raio em até 2 monstros (2 SQMs) por 80 Energia (Recarga: 1.6s)",
			stats = { ml = 1, energyPct = 5, highManaDmgPct = 6, chainShockChance = 14, chainShockDmg = 80 }
		},
		[12] = {
			power = "Fagulha Subversiva",
			desc = "[Passivo] +1 ML, +4% Dano Energia | [Ao acertar Energia/Físico: 10% chance] Raio em até 2 monstros (2 SQMs) por 65 Energia (Recarga: 1.6s) | [Ao atacar com Mana <=55%] Restaura +45 Mana (Recarga: 2.2s)",
			stats = { ml = 1, energyPct = 4, chainShockChance = 10, chainShockDmg = 65 },
			mechanics = {
				{ kind = "mana_refund", id = "i18390_v12_mrf", trigger = "attack", maxManaBelowPct = 55, refundMana = 45, icdMs = 2200, effect = CONST_ME_ENERGYHIT }
			}
		}
	},
	[8910] = { -- Underworld Rod
		[13] = {
			power = "Raízes Necróticas",
			desc = "[Passivo] +1 ML, +5% Dano Terra | [Ao acertar Terra/Físico: 12% chance] Veneno de 60/s por 3s (50% PvP; Recarga: 1.6s) | [Ao abater monstro] +140 HP, +110 Mana (Recarga: 1.5s)",
			stats = { ml = 1, earthPct = 5, poisonChance = 12, poisonDmg = 60, killHealHp = 140, killHealMana = 110 }
		},
		[14] = {
			power = "Geada do Submundo",
			desc = "[Passivo] +2 ML, +4% Dano Gelo, +8% Dano em alvo com DoT | [Ao acertar Death/Energia/Físico: 15% chance] Maldição de 65/s por 3s (50% PvP; Recarga: 1.6s) | [Ao acertar alvo sob Maldição] Dano extra Gelo (24% do golpe + 50, máx. 390; restaura 20% do bônus em Mana; 50% PvP; Recarga: 1.8s)",
			stats = { ml = 2, icePct = 4, dotAmpPct = 8, curseChance = 15, curseDmg = 65 },
			mechanics = {
				{ kind = "cond_exploit", id = "i8910_v14_exp", requires = "curse", pctOfHit = 0.24, baseBonus = 50, manaPct = 0.2, maxDmg = 390, icdMs = 1800, dmgType = COMBAT_ICEDAMAGE, effect = CONST_ME_ICEATTACK }
			}
		}
	},
	[30693] = { -- Rod of Destruction
		[13] = {
			power = "Erupção Telúrica",
			desc = "[Passivo] +2 ML, +5% Dano Terra | [Ao acertar Terra/Físico: 12% chance] Veneno de 65/s por 3s (50% PvP; Recarga: 1.6s) | [Ao acertar alvo sob Veneno] Dano extra Terra (22% do golpe + 50, máx. 410; 65% em até 3 monstros 3x3; 50% PvP; Recarga: 1.8s)",
			stats = { ml = 2, earthPct = 5, poisonChance = 12, poisonDmg = 65 },
			mechanics = {
				{ kind = "cond_exploit", id = "i30693_v13_exp", requires = "poison", pctOfHit = 0.22, baseBonus = 50, splashRadius = 1, maxDmg = 410, icdMs = 1800, dmgType = COMBAT_EARTHDAMAGE, effect = CONST_ME_GREEN_RINGS }
			}
		},
		[14] = {
			power = "Zero Absoluto",
			desc = "[Passivo] +2 ML, +5% Dano Gelo | [Ao acertar Gelo/Físico: 18% chance] Slow de -32% por 2.6s (Recarga: 1.8s) | [Ao acertar alvo sob Slow] Dano extra Gelo (28% do golpe + 60, máx. 440; 50% PvP; Recarga: 1.8s)",
			stats = { ml = 2, icePct = 5, frostSlowChance = 18, frostSlowPct = 32 },
			mechanics = {
				{ kind = "cond_exploit", id = "i30693_v14_exp", requires = "slow", pctOfHit = 0.28, baseBonus = 60, maxDmg = 440, icdMs = 1800, dmgType = COMBAT_ICEDAMAGE, effect = CONST_ME_ICEATTACK }
			}
		}
	},
	[18411] = { -- Muck Rod
		[13] = {
			power = "Lodo Restaurador",
			desc = "[Passivo] +1 ML | [Ao acertar Terra/Físico: 16% chance] Veneno de 65/s por 3s (50% PvP; Recarga: 1.6s) | [Ao acertar alvo sob Veneno] Dano extra Terra (25% do golpe + 50, máx. 420; cura 35% do bônus em HP; 50% PvP; Recarga: 1.8s)",
			stats = { ml = 1, poisonChance = 16, poisonDmg = 65 },
			mechanics = {
				{ kind = "cond_exploit", id = "i18411_v13_exp", requires = "poison", pctOfHit = 0.25, baseBonus = 50, healPct = 0.35, maxDmg = 420, icdMs = 1800, dmgType = COMBAT_EARTHDAMAGE, effect = CONST_ME_GREEN_RINGS }
			}
		}
	},
	[18412] = { -- Glacial Rod
		[14] = {
			power = "Estalactite Perfurante",
			desc = "[Passivo] +1 ML, +5% Dano Gelo | [Ao acertar] +1 carga (máx. 3, dura 6s, mín. 0.9s/carga); na 3ª causa 130 + 1.7x ML Gelo no alvo (50% PvP) (Recarga: 4s)",
			stats = { ml = 1, icePct = 5 },
			mechanics = {
				{ kind = "charge", id = "i18412_v14_chg", trigger = "hit", maxStacks = 3, stackIcdMs = 900, durationMs = 6000, climaxIcdMs = 4000, climaxType = "burst", baseDmg = 130, scaleStat = "ml", scaleMult = 1.7, dmgType = COMBAT_ICEDAMAGE, effect = CONST_ME_ICETORNADO, distEffect = CONST_ANI_ICE }
			}
		}
	},
	[32417] = { -- Falcon Wand
		[11] = {
			power = "Voo da Fênix",
			desc = "[Passivo] +2 ML, +4% Chance Crítica | [Ao acertar] Marca Solar (+8% dano Fogo no alvo, dura 4s; Recarga: 3.5s) | [Ao acertar: 20% chance] Eco após 160ms de 40% do golpe em Fogo (máx. 450; 50% PvP; Recarga: 2.4s)",
			stats = { ml = 2, critChance = 4 },
			mechanics = {
				{ kind = "elemental_mark", id = "i32417_v11_mrk", markKind = "fire", bonusPct = 8, durationSec = 4, icdMs = 3500, effect = CONST_ME_HITBYFIRE },
				{ kind = "echo_strike", id = "i32417_v11_echo", chance = 20, pctOfHit = 0.4, maxDmg = 450, delayMs = 160, icdMs = 2400, dmgType = COMBAT_FIREDAMAGE, effect = CONST_ME_FIREATTACK, distEffect = CONST_ANI_FIRE }
			}
		},
		[12] = {
			power = "Olhar Crepuscular",
			desc = "[Passivo] +2 ML, 3% do dano Death/Energia em Mana (50% PvP) | [Ao acertar] +1 carga (máx. 4, dura 6.5s, mín. 0.8s/carga); na 4ª gera Barreira de 9% Max HP (máx. 750, dura 4.5s) (Recarga: 6s)",
			stats = { ml = 2, siphonManaPct = 3 },
			mechanics = {
				{ kind = "charge", id = "i32417_v12_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 6000, climaxType = "barrier", barrierPct = 9, effect = CONST_ME_MORTAREA }
			}
		}
	},
	[32416] = { -- Falcon Rod
		[13] = {
			power = "Asas do Santuário",
			desc = "[Passivo] +2 ML, +8% Eficácia de Curas | [Ao curar] Pulso Vital em aliado ferido a 4 SQMs: cura 135 + 1.6x ML (50% solo; Recarga: 4s)",
			stats = { ml = 2, healAmpPct = 8 },
			mechanics = {
				{ kind = "ally_pulse", id = "i32416_v13_pls", trigger = "heal", healBase = 135, scaleStat = "ml", scaleMult = 1.6, soloFactor = 0.5, radius = 4, icdMs = 4000, effect = CONST_ME_MAGIC_GREEN }
			}
		},
		[14] = {
			power = "Correntes Árticas",
			desc = "[Passivo] +2 ML, +6% Dano Gelo | [Alvo >=4 SQMs] +8% Dano | [Ao acertar: 20% chance] Eco após 160ms de 38% do golpe em Gelo (máx. 440; 50% PvP; Recarga: 2.4s)",
			stats = { ml = 2, icePct = 6, sniperPct = 8 },
			mechanics = {
				{ kind = "echo_strike", id = "i32416_v14_echo", chance = 20, pctOfHit = 0.38, maxDmg = 440, delayMs = 160, icdMs = 2400, dmgType = COMBAT_ICEDAMAGE, effect = CONST_ME_ICEATTACK, distEffect = CONST_ANI_SMALLICE }
			}
		}
	},
	[29005] = { -- Dream Blossom Staff
		[13] = {
			power = "Pólen Onírico",
			desc = "[Passivo] +1 ML, +6% Eficácia de Curas | [Ao curar] +1 carga (máx. 3, dura 7s, mín. 0.9s/carga); na 3ª cura aliado ferido em 4 SQMs (140 + 1.6x ML + 80 Mana; 70% solo) (Recarga: 5s)",
			stats = { ml = 1, healAmpPct = 6 },
			mechanics = {
				{ kind = "charge", id = "i29005_v13_chg", trigger = "heal", maxStacks = 3, stackIcdMs = 900, durationMs = 7000, climaxIcdMs = 5000, climaxType = "heal_pulse", baseDmg = 140, scaleStat = "ml", scaleMult = 1.6, manaAmt = 80, effect = CONST_ME_MAGIC_GREEN }
			}
		},
		[14] = {
			power = "Orvalho de Inverno",
			desc = "[Passivo] +1 ML, +15 Velocidade, +5% Dano Gelo | [Ao acertar Gelo/Físico: 14% chance] Slow de -28% por 2.6s (Recarga: 1.8s) | [Ao acertar: 20% chance] Eco após 160ms de 35% do golpe em Gelo (máx. 420; 50% PvP; Recarga: 2.5s)",
			stats = { ml = 1, speed = 15, icePct = 5, frostSlowChance = 14, frostSlowPct = 28 },
			mechanics = {
				{ kind = "echo_strike", id = "i29005_v14_echo", chance = 20, pctOfHit = 0.35, maxDmg = 420, delayMs = 160, icdMs = 2500, dmgType = COMBAT_ICEDAMAGE, effect = CONST_ME_ICETORNADO }
			}
		}
	},
	[32522] = { -- Deepling Ceremonial Dagger
		[12] = {
			power = "Adaga Ritualística",
			desc = "[Passivo] +2 ML, +5% Dano Death, 2% do dano Death/Energia em Mana (50% PvP) | [Mana >=70%] +10% Dano | [Ao acertar Death/Energia/Físico: 12% chance] Maldição de 65/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { ml = 2, siphonManaPct = 2, deathPct = 5, highManaDmgPct = 10, curseChance = 12, curseDmg = 65 }
		},
		[14] = {
			power = "Ritual das Profundezas",
			desc = "[Passivo] +1 ML, +3% Mana Leech | [Alvo >=4 SQMs] +7% Dano | [Ao acertar] Marca Glacial (+8% dano Gelo no alvo, dura 4s; Recarga: 3.5s)",
			stats = { ml = 1, manaLeech = 3, sniperPct = 7 },
			mechanics = {
				{ kind = "elemental_mark", id = "i32522_v14_mrk", markKind = "ice", bonusPct = 8, durationSec = 4, icdMs = 3500, effect = CONST_ME_ICEATTACK }
			}
		}
	},
	[25422] = { -- Ferumbras' Staff
		[11] = {
			power = "Cetro do Cataclismo",
			desc = "[Passivo] +3 ML, +10% Dano Crítico | [Mana >=70%] +9% Dano | [Trade-off] +3% Dano Recebido",
			stats = { ml = 3, critDamage = 10, highManaDmgPct = 9, berserkTakenPct = 3 }
		},
		[12] = {
			power = "Domínio do Arquimago",
			desc = "[Passivo] +3 ML, +5% Dano Death | [Ao acertar] +1 carga (máx. 3, dura 6.5s, mín. 0.9s/carga); na 3ª restaura 5% Max Mana (mín. 40) (Recarga: 5s)",
			stats = { ml = 3, deathPct = 5 },
			mechanics = {
				{ kind = "charge", id = "i25422_v12_chg", trigger = "hit", maxStacks = 3, stackIcdMs = 900, durationMs = 6500, climaxIcdMs = 5000, climaxType = "mana_surge", manaPct = 5, effect = CONST_ME_MAGIC_BLUE }
			}
		}
	},
	[2186] = { -- Moonlight Rod
		[13] = {
			power = "Seiva do Luar",
			desc = "[Passivo] +1 ML, +5% Dano Terra | [Ao acertar Terra/Físico: 14% chance] Veneno de 55/s por 3s (50% PvP; Recarga: 1.6s) | [Ao atacar] Restaura +35 Mana (Recarga: 2.4s)",
			stats = { ml = 1, earthPct = 5, poisonChance = 14, poisonDmg = 55 },
			mechanics = {
				{ kind = "mana_refund", id = "i2186_v13_mrf", trigger = "attack", refundMana = 35, icdMs = 2400, effect = CONST_ME_MAGIC_BLUE }
			}
		},
		[14] = {
			power = "Orvalho Lunar",
			desc = "[Passivo] +1 ML, +4% Dano Gelo | [Ao acertar Gelo/Físico: 15% chance] Slow de -26% por 2.6s (Recarga: 1.8s) | [Ao atacar] Restaura +35 Mana (Recarga: 2.2s)",
			stats = { ml = 1, icePct = 4, frostSlowChance = 15, frostSlowPct = 26 },
			mechanics = {
				{ kind = "mana_refund", id = "i2186_v14_mrf", trigger = "attack", refundMana = 35, icdMs = 2200, effect = CONST_ME_MAGIC_BLUE }
			}
		}
	},
	[8920] = { -- Wand of Starstorm
		[11] = {
			power = "Fagulha Estelar",
			desc = "[Passivo] +2 ML, +5% Dano Energia | [Mana >=70%] +6% Dano | [Ao acertar Energia/Físico: 12% chance] Raio em até 2 monstros (2 SQMs) por 65 Energia (Recarga: 1.6s)",
			stats = { ml = 2, energyPct = 5, highManaDmgPct = 6, chainShockChance = 12, chainShockDmg = 65 }
		},
		[12] = {
			power = "Chuva Estelar",
			desc = "[Passivo] +2 ML, +5% Dano Energia, 3% do dano Death/Energia em Mana (50% PvP) | [Ao atacar com Mana <=60%] Restaura +40 Mana (Recarga: 2.4s)",
			stats = { ml = 2, siphonManaPct = 3, energyPct = 5 },
			mechanics = {
				{ kind = "mana_refund", id = "i8920_v12_mrf", trigger = "attack", maxManaBelowPct = 60, refundMana = 40, icdMs = 2400, effect = CONST_ME_ENERGYHIT }
			}
		}
	},
	[29060] = { -- Wand of Darkness
		[11] = {
			power = "Chama Profana",
			desc = "[Passivo] +2 ML, +5% Dano Fogo | [Ao acertar alvo sob Queimadura] Dano extra Death (25% do golpe + 50, máx. 410; 50% PvP; Recarga: 2.6s)",
			stats = { ml = 2, firePct = 5 },
			mechanics = {
				{ kind = "cond_exploit", id = "i29060_v11_exp", requires = "fire", pctOfHit = 0.25, baseBonus = 50, maxDmg = 410, icdMs = 2600, dmgType = COMBAT_DEATHDAMAGE, effect = CONST_ME_MORTAREA }
			}
		},
		[12] = {
			power = "Eclipse da Destruição",
			desc = "[Passivo] +2 ML, +6% Dano Death, +5% Dano em alvo <=40% HP | [Ao acertar Death/Energia/Físico: 12% chance] Maldição de 60/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { ml = 2, deathPct = 6, executePct = 5, curseChance = 12, curseDmg = 60 }
		}
	},
	[32523] = { -- Deepling Fork
		[13] = {
			power = "Maré Abissal",
			desc = "[Passivo] +2 ML, +5% Eficácia de Curas | [Ao curar] Barreira de 7% Max HP (teto 15% HP/750, dura 4.5s; Recarga: 8s)",
			stats = { ml = 2, healAmpPct = 5 },
			mechanics = {
				{ kind = "barrier", id = "i32523_v13_bar", trigger = "on_heal", durationMs = 4500, pctMaxHp = 7, icdMs = 8000, effect = CONST_ME_MAGIC_BLUE }
			}
		},
		[14] = {
			power = "Tridente dos Mares",
			desc = "[Passivo] +2 ML, +6% Dano Gelo, +7% Res. Gelo | [Alvo >=4 SQMs] +5% Dano",
			stats = { ml = 2, icePct = 6, sniperPct = 5, iceResPct = 7 }
		}
	},
	[2187] = { -- Wand of Inferno
		[11] = {
			power = "Brasa Ancestral",
			desc = "[Passivo] +1 ML, +5% Dano Fogo, +6% Dano em alvo com DoT | [Ao acertar Fogo/Físico: 16% chance] Queimadura de 65/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { ml = 1, firePct = 5, dotAmpPct = 6, burnChance = 16, burnDmg = 65 }
		},
		[12] = {
			power = "Pira do Abismo",
			desc = "[Passivo] +1 ML, +4% Dano Fogo, +4% Dano Death | [Ao acertar] +1 carga (máx. 4, dura 6.5s, mín. 0.8s/carga); na 4ª causa 115 + 1.5x ML Fogo no alvo (50% PvP) (Recarga: 4.5s)",
			stats = { ml = 1, firePct = 4, deathPct = 4 },
			mechanics = {
				{ kind = "charge", id = "i2187_v12_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 4500, climaxType = "burst", baseDmg = 115, scaleStat = "ml", scaleMult = 1.5, dmgType = COMBAT_FIREDAMAGE, effect = CONST_ME_HITBYFIRE }
			}
		}
	},
	[2188] = { -- Wand of Decay
		[11] = {
			power = "Fagulha Cáustica",
			desc = "[Passivo] +1 ML, +7% Dano em alvo com DoT | [Ao acertar Fogo/Físico: 14% chance] Queimadura de 60/s por 3s (50% PvP; Recarga: 1.6s) | [Ao abater monstro] +90 Mana (Recarga: 1.5s)",
			stats = { ml = 1, dotAmpPct = 7, burnChance = 14, burnDmg = 60, killHealMana = 90 }
		},
		[12] = {
			power = "Decomposição Arcana",
			desc = "[Passivo] +2 ML, +5% Dano Death | [Ao acertar Death/Energia/Físico: 14% chance] Maldição de 65/s por 3s (50% PvP; Recarga: 1.6s) | [Ao acertar alvo sob Maldição] Dano extra Death (24% do golpe + 45, máx. 380; 50% PvP; Recarga: 1.8s)",
			stats = { ml = 2, deathPct = 5, curseChance = 14, curseDmg = 65 },
			mechanics = {
				{ kind = "cond_exploit", id = "i2188_v12_exp", requires = "curse", pctOfHit = 0.24, baseBonus = 45, maxDmg = 380, icdMs = 1800, dmgType = COMBAT_DEATHDAMAGE, effect = CONST_ME_MORTAREA }
			}
		}
	},
	[2189] = { -- Wand of Cosmic Energy
		[11] = {
			power = "Pulso Cósmico",
			desc = "[Passivo] +1 ML, +3% Chance Crítica, +6% Dano Energia | [Ao acertar Energia/Físico: 12% chance] Raio em até 2 monstros (2 SQMs) por 70 Energia (Recarga: 1.6s)",
			stats = { ml = 1, critChance = 3, energyPct = 6, chainShockChance = 12, chainShockDmg = 70 }
		},
		[12] = {
			power = "Vórtice Sideral",
			desc = "[Passivo] +2 ML, +5% Dano Energia, 2% do dano Death/Energia em Mana (50% PvP) | [Mana >=70%] +7% Dano",
			stats = { ml = 2, siphonManaPct = 2, energyPct = 5, highManaDmgPct = 7 }
		}
	},
	[2190] = { -- Wand of Vortex
		[11] = {
			power = "Espiral Voltaica",
			desc = "[Passivo] +1 ML, +15 Velocidade, +4% Dano Energia | [Ao acertar Energia/Físico: 12% chance] Raio em até 2 monstros (2 SQMs) por 65 Energia (Recarga: 1.6s)",
			stats = { ml = 1, speed = 15, energyPct = 4, chainShockChance = 12, chainShockDmg = 65 }
		},
		[12] = {
			power = "Turbulência Etérea",
			desc = "[Passivo] +1 ML, +4% Dano Energia, +3% Esquiva (Recarga global 1.2s) | [Ao atacar com Mana <=65%] Restaura +40 Mana (Recarga: 2.2s)",
			stats = { ml = 1, energyPct = 4, dodgePct = 3 },
			mechanics = {
				{ kind = "mana_refund", id = "i2190_v12_mrf", trigger = "attack", maxManaBelowPct = 65, refundMana = 40, icdMs = 2200, effect = CONST_ME_ENERGYHIT }
			}
		}
	},
	[2191] = { -- Wand of Dragonbreath
		[11] = {
			power = "Sopro do Dragão",
			desc = "[Passivo] +1 ML, +5% Dano Fogo, +6% Res. Fogo | [Ao acertar] Marca Solar (+7% dano Fogo no alvo, dura 4s; Recarga: 3.6s)",
			stats = { ml = 1, firePct = 5, fireResPct = 6 },
			mechanics = {
				{ kind = "elemental_mark", id = "i2191_v11_mrk", markKind = "fire", bonusPct = 7, durationSec = 4, icdMs = 3600, effect = CONST_ME_HITBYFIRE }
			}
		},
		[12] = {
			power = "Chama do Dragão",
			desc = "[Passivo] +1 ML, +4% Dano Fogo, +6% Res. Fogo | [Ao acertar Fogo/Físico: 14% chance] Queimadura de 60/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { ml = 1, firePct = 4, fireResPct = 6, burnChance = 14, burnDmg = 60 }
		}
	},
	[8921] = { -- Wand of Draconia
		[11] = {
			power = "Fogo de Dracônia",
			desc = "[Passivo] +2 ML, +8% Dano Crítico, +4% Dano Fogo | [Ao acertar Fogo/Físico: 14% chance] Queimadura de 65/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { ml = 2, critDamage = 8, firePct = 4, burnChance = 14, burnDmg = 65 }
		},
		[12] = {
			power = "Cinza Dracônica",
			desc = "[Passivo] +1 ML, +4% Dano Death, +5% Dano em alvo <=40% HP | [Ao acertar: 25% chance] Restaura +2% Max Mana (Recarga: 2.2s)",
			stats = { ml = 1, deathPct = 4, executePct = 5 },
			mechanics = {
				{ kind = "vital_leech_proc", id = "i8921_v12_vit", trigger = "hit", chance = 25, hpBelowPct = 100, manaPctMaxMana = 2, icdMs = 2200, effect = CONST_ME_MAGIC_BLUE }
			}
		}
	},
	[8922] = { -- Wand of Voodoo
		[11] = {
			power = "Chama Maldita",
			desc = "[Passivo] +1 ML, +4% Dano Fogo, +7% Dano em alvo com DoT | [Ao acertar Fogo/Físico: 12% chance] Queimadura de 60/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { ml = 1, firePct = 4, dotAmpPct = 7, burnChance = 12, burnDmg = 60 }
		},
		[12] = {
			power = "Ritual Vodu",
			desc = "[Passivo] +2 ML, +5% Dano Death, +8% Dano em alvo com DoT | [Ao acertar Death/Energia/Físico: 16% chance] Maldição de 70/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { ml = 2, deathPct = 5, dotAmpPct = 8, curseChance = 16, curseDmg = 70 }
		}
	},
	[13760] = { -- Wand of Dimensions
		[11] = {
			power = "Pulso Planar",
			desc = "[Passivo] +1 ML, +5% Dano Energia | [Mana >=70%] +7% Dano",
			stats = { ml = 1, energyPct = 5, highManaDmgPct = 7 }
		},
		[12] = {
			power = "Fenda Dimensional",
			desc = "[Passivo] +2 ML | [Sob Utamo Vita] -8% Dano Recebido | [Ao acertar: 20% chance] Eco após 160ms de 38% do golpe em Energia (máx. 430; 50% PvP; Recarga: 2.4s)",
			stats = { ml = 2, manaShieldEffPct = 8 },
			mechanics = {
				{ kind = "echo_strike", id = "i13760_v12_echo", chance = 20, pctOfHit = 0.38, maxDmg = 430, delayMs = 160, icdMs = 2400, dmgType = COMBAT_ENERGYDAMAGE, effect = CONST_ME_ENERGYHIT, distEffect = CONST_ANI_ENERGY }
			}
		}
	},
	[13880] = { -- Shimmer Wand
		[11] = {
			power = "Brilho Incandescente",
			desc = "[Passivo] +1 ML, +3% Chance Crítica, +4% Dano Fogo | [Ao acertar] +1 carga (máx. 4, dura 6.5s, mín. 0.8s/carga); na 4ª restaura 4% Max HP e 3% Max Mana (Recarga: 5s)",
			stats = { ml = 1, critChance = 3, firePct = 4 },
			mechanics = {
				{ kind = "charge", id = "i13880_v11_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 5000, climaxType = "vital_surge", healPct = 4, manaPct = 3, effect = CONST_ME_FIREATTACK }
			}
		},
		[12] = {
			power = "Miragem Arcana",
			desc = "[Passivo] +1 ML, +4% Dano Energia, +3% Esquiva (Recarga global 1.2s) | [Ao esquivar] +24 Velocidade (2.5s), +2% Max Mana (Recarga: 2s)",
			stats = { ml = 1, energyPct = 4, dodgePct = 3 },
			mechanics = {
				{ kind = "dodge_react", id = "i13880_v12_ddg", manaGainPct = 2, hasteSpeed = 24, hasteMs = 2500, icdMs = 2000 }
			}
		}
	},
	[25887] = { -- Wand of Mayhem
		[11] = {
			power = "Caos Piroclástico",
			desc = "[Passivo] +2 ML, +4% Chance Crítica, +10% Dano Crítico | [Ao acertar: 20% chance] Eco após 150ms de 40% do golpe em Fogo (máx. 460; 50% PvP; Recarga: 2.3s) | [Trade-off] +3% Dano Recebido",
			stats = { ml = 2, critChance = 4, critDamage = 10, berserkTakenPct = 3 },
			mechanics = {
				{ kind = "echo_strike", id = "i25887_v11_echo", chance = 20, pctOfHit = 0.4, maxDmg = 460, delayMs = 150, icdMs = 2300, dmgType = COMBAT_FIREDAMAGE, effect = CONST_ME_FIREAREA }
			}
		},
		[12] = {
			power = "Frenesi Entrópico",
			desc = "[Passivo] +2 ML, +4% Chance Crítica, +6% Dano em alvo <=40% HP | [Ao acertar] Marca Entrópica (+8% dano Death/Energia no alvo, dura 4s; Recarga: 3.5s) | [Trade-off] +3% Dano Recebido",
			stats = { ml = 2, critChance = 4, executePct = 6, berserkTakenPct = 3 },
			mechanics = {
				{ kind = "elemental_mark", id = "i25887_v12_mrk", markKind = "death", bonusPct = 8, durationSec = 4, icdMs = 3500, effect = CONST_ME_MORTAREA }
			}
		}
	},
	[25951] = { -- Wand of Remedy
		[11] = {
			power = "Chama Restauradora",
			desc = "[Passivo] +2 ML, +3% Life Leech, +3% Mana Leech | [Ao acertar com HP <=65%: 26% chance] Restaura +2% Max HP e +2% Max Mana (Recarga: 2.2s)",
			stats = { ml = 2, lifeLeech = 3, manaLeech = 3 },
			mechanics = {
				{ kind = "vital_leech_proc", id = "i25951_v11_vit", trigger = "hit", chance = 26, hpBelowPct = 65, healPctMaxHp = 2, manaPctMaxMana = 2, icdMs = 2200, effect = CONST_ME_MAGIC_GREEN }
			}
		},
		[12] = {
			power = "Transfusão do Vazio",
			desc = "[Passivo] +2 ML, +3% Life Leech, 3% do dano Death/Energia em Mana (50% PvP) | [Ao atacar com HP <=75%] Barreira de 7% Max HP (teto 15% HP/750, dura 4.5s; Recarga: 8s)",
			stats = { ml = 2, lifeLeech = 3, siphonManaPct = 3 },
			mechanics = {
				{ kind = "barrier", id = "i25951_v12_bar", trigger = "on_attack", durationMs = 4500, hpBelowPct = 75, pctMaxHp = 7, icdMs = 8000, effect = CONST_ME_MORTAREA }
			}
		}
	},
	[25991] = { -- Wand of Carving
		[11] = {
			power = "Talha Solar",
			desc = "[Passivo] +2 ML, +5% Dano Fogo | [Alvo >=4 SQMs] +7% Dano | [Ao acertar] +1 carga (máx. 3, dura 6s, mín. 0.9s/carga); na 3ª causa 125 + 1.7x ML Fogo no alvo (50% PvP) (Recarga: 4.2s)",
			stats = { ml = 2, firePct = 5, sniperPct = 7 },
			mechanics = {
				{ kind = "charge", id = "i25991_v11_chg", trigger = "hit", maxStacks = 3, stackIcdMs = 900, durationMs = 6000, climaxIcdMs = 4200, climaxType = "burst", baseDmg = 125, scaleStat = "ml", scaleMult = 1.7, dmgType = COMBAT_FIREDAMAGE, effect = CONST_ME_EXPLOSIONHIT }
			}
		},
		[12] = {
			power = "Incisão Umbral",
			desc = "[Passivo] +2 ML, +8% Dano Crítico, +5% Dano Death | [Ao acertar alvo sob Maldição] Dano extra Death (25% do golpe + 50, máx. 420; 50% PvP; Recarga: 1.8s)",
			stats = { ml = 2, critDamage = 8, deathPct = 5 },
			mechanics = {
				{ kind = "cond_exploit", id = "i25991_v12_exp", requires = "curse", pctOfHit = 0.25, baseBonus = 50, maxDmg = 420, icdMs = 1800, dmgType = COMBAT_DEATHDAMAGE, effect = CONST_ME_MORTAREA }
			}
		}
	},
	[2181] = { -- Terra Rod
		[13] = {
			power = "Broto Sismoterrestre",
			desc = "[Passivo] +1 ML, +5% Dano Terra | [Ao acertar Terra/Físico: 14% chance] Veneno de 60/s por 3s (50% PvP; Recarga: 1.6s) | [Ao acertar] Marca Telúrica (+8% dano Terra no alvo, dura 4s; Recarga: 3.5s)",
			stats = { ml = 1, earthPct = 5, poisonChance = 14, poisonDmg = 60 },
			mechanics = {
				{ kind = "elemental_mark", id = "i2181_v13_mrk", markKind = "earth", bonusPct = 8, durationSec = 4, icdMs = 3500, effect = CONST_ME_GREEN_RINGS }
			}
		},
		[14] = {
			power = "Geada Terrestre",
			desc = "[Passivo] +1 ML, +4% Dano Gelo, +6% Dano em alvo com Slow, +7% Res. Terra",
			stats = { ml = 1, icePct = 4, ccAmpPct = 6, earthResPct = 7 }
		}
	},
	[2182] = { -- Snakebite Rod
		[13] = {
			power = "Presa Peçonhenta",
			desc = "[Passivo] +1 ML, +8% Dano em alvo com DoT | [Ao acertar Terra/Físico: 16% chance] Veneno de 65/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { ml = 1, dotAmpPct = 8, poisonChance = 16, poisonDmg = 65 }
		},
		[14] = {
			power = "Veneno Ártico",
			desc = "[Passivo] +1 ML, +4% Dano Gelo, +6% Dano em alvo com DoT | [Ao acertar Terra/Físico: 14% chance] Veneno de 60/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { ml = 1, icePct = 4, dotAmpPct = 6, poisonChance = 14, poisonDmg = 60 }
		}
	},
	[2183] = { -- Hailstorm Rod
		[13] = {
			power = "Tempestade Úmida",
			desc = "[Passivo] +1 ML, +14 Mana/s, +6% Eficácia de Curas, +7% Res. Gelo",
			stats = { ml = 1, manaRegen = 14, healAmpPct = 6, iceResPct = 7 }
		},
		[14] = {
			power = "Saraivada de Granizo",
			desc = "[Passivo] +2 ML, +5% Dano Gelo, +7% Dano em alvo com Slow | [Ao acertar Gelo/Físico: 16% chance] Slow de -28% por 2.6s (Recarga: 1.8s)",
			stats = { ml = 2, icePct = 5, ccAmpPct = 7, frostSlowChance = 16, frostSlowPct = 28 }
		}
	},
	[2185] = { -- Necrotic Rod
		[13] = {
			power = "Ciclo Putrefato",
			desc = "[Passivo] +1 ML, +5% Eficácia de Curas, +4% Dano Terra | [Ao abater monstro] +130 HP, +90 Mana (Recarga: 1.5s)",
			stats = { ml = 1, healAmpPct = 5, earthPct = 4, killHealHp = 130, killHealMana = 90 }
		},
		[14] = {
			power = "Sopro Tumular",
			desc = "[Passivo] +1 ML, +4% Dano Death, +4% Dano Gelo | [Ao acertar Death/Energia/Físico: 14% chance] Maldição de 60/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { ml = 1, deathPct = 4, icePct = 4, curseChance = 14, curseDmg = 60 }
		}
	},
	[8911] = { -- Northwind Rod
		[13] = {
			power = "Brisa do Norte",
			desc = "[Passivo] +1 ML, +15 Velocidade, +5% Eficácia de Curas, +6% Res. Gelo",
			stats = { ml = 1, speed = 15, healAmpPct = 5, iceResPct = 6 }
		},
		[14] = {
			power = "Vento Boreal",
			desc = "[Passivo] +1 ML, +15 Velocidade, +5% Dano Gelo | [Alvo >=4 SQMs] +6% Dano",
			stats = { ml = 1, speed = 15, icePct = 5, sniperPct = 6 }
		}
	},
	[8912] = { -- Springsprout Rod
		[13] = {
			power = "Germinação Vital",
			desc = "[Passivo] +1 ML, +15 Mana/s, +7% Eficácia de Curas | [Ao curar] Restaura +45 Mana (Recarga: 2.5s)",
			stats = { ml = 1, manaRegen = 15, healAmpPct = 7 },
			mechanics = {
				{ kind = "mana_refund", id = "i8912_v13_mrf", trigger = "heal", refundMana = 45, icdMs = 2500, effect = CONST_ME_MAGIC_GREEN }
			}
		},
		[14] = {
			power = "Despertar da Primavera",
			desc = "[Passivo] +1 ML, +15 Mana/s, +16 Velocidade | [Mana >=70%] +6% Dano",
			stats = { ml = 1, manaRegen = 15, speed = 16, highManaDmgPct = 6 }
		}
	},
	[13872] = { -- Shimmer Rod
		[13] = {
			power = "Cintilação Silvestre",
			desc = "[Passivo] +1 ML, +6% Eficácia de Curas, +4% Dano Terra | [Ao acertar] Pulso Vital em aliado ferido a 4 SQMs: cura 110 + 1.3x ML (50% solo; Recarga: 4.5s)",
			stats = { ml = 1, healAmpPct = 6, earthPct = 4 },
			mechanics = {
				{ kind = "ally_pulse", id = "i13872_v13_pls", trigger = "hit", healBase = 110, scaleStat = "ml", scaleMult = 1.3, soloFactor = 0.5, radius = 4, icdMs = 4500, effect = CONST_ME_MAGIC_GREEN }
			}
		},
		[14] = {
			power = "Prisma Congelante",
			desc = "[Passivo] +1 ML, +5% Dano Gelo, +3% Esquiva (Recarga global 1.2s) | [Ao esquivar] contra-ataque Gelo (80 + 1.4x ML <=6 SQMs; 50% PvP) (Recarga: 2.1s)",
			stats = { ml = 1, icePct = 5, dodgePct = 3 },
			mechanics = {
				{ kind = "dodge_react", id = "i13872_v14_ddg", counterDmg = 80, scaleStat = "ml", scaleMult = 1.4, icdMs = 2100, dmgType = COMBAT_ICEDAMAGE, effect = CONST_ME_ICEATTACK, distEffect = CONST_ANI_SMALLICE }
			}
		}
	},
	[24839] = { -- Ogre Scepta
		[13] = {
			power = "Totem da Selva",
			desc = "[Passivo] +1 ML, +160 Max HP, +6% Dano Terra | [Melee <=1 SQM] -5% Dano Recebido",
			stats = { ml = 1, maxHp = 160, earthPct = 6, boxDefPct = 5 }
		}
	},
	[25888] = { -- Rod of Mayhem
		[13] = {
			power = "Fúria da Natureza",
			desc = "[Passivo] +2 ML, +4% Chance Crítica, +5% Dano Terra | [Ao acertar] +1 carga (máx. 4, dura 6.5s, mín. 0.8s/carga); na 4ª explode Terra 3x3 (120 + 1.5x ML no alvo; 75% em até 3 monstros adjacentes; 50% PvP) (Recarga: 4.5s)",
			stats = { ml = 2, critChance = 4, earthPct = 5 },
			mechanics = {
				{ kind = "charge", id = "i25888_v13_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 4500, climaxType = "area_burst", baseDmg = 120, scaleStat = "ml", scaleMult = 1.5, dmgType = COMBAT_EARTHDAMAGE, effect = CONST_ME_GREEN_RINGS }
			}
		},
		[14] = {
			power = "Ruptura Glacial",
			desc = "[Passivo] +2 ML, +4% Chance Crítica, +10% Dano Crítico | [Ao acertar: 20% chance] Eco após 150ms de 40% do golpe em Gelo (máx. 460; 50% PvP; Recarga: 2.3s) | [Trade-off] +3% Dano Recebido",
			stats = { ml = 2, critChance = 4, critDamage = 10, berserkTakenPct = 3 },
			mechanics = {
				{ kind = "echo_strike", id = "i25888_v14_echo", chance = 20, pctOfHit = 0.4, maxDmg = 460, delayMs = 150, icdMs = 2300, dmgType = COMBAT_ICEDAMAGE, effect = CONST_ME_ICETORNADO }
			}
		}
	},
	[25955] = { -- Rod of Remedy
		[13] = {
			power = "Bálsamo Ancestral",
			desc = "[Passivo] +2 ML, +3% Life Leech, +8% Eficácia de Curas | [Ao curar] Pulso Vital em aliado ferido a 4 SQMs: cura 130 + 1.5x ML + 45 Mana (50% solo; Recarga: 4.2s)",
			stats = { ml = 2, lifeLeech = 3, healAmpPct = 8 },
			mechanics = {
				{ kind = "ally_pulse", id = "i25955_v13_pls", trigger = "heal", healBase = 130, scaleStat = "ml", scaleMult = 1.5, manaAmount = 45, soloFactor = 0.5, radius = 4, icdMs = 4200, effect = CONST_ME_MAGIC_GREEN }
			}
		},
		[14] = {
			power = "Drenagem Boreal",
			desc = "[Passivo] +2 ML, +3% Life Leech, +3% Mana Leech | [Ao acertar] +1 carga (máx. 4, dura 6.5s, mín. 0.8s/carga); na 4ª restaura 4% Max HP e 4% Max Mana (Recarga: 5s)",
			stats = { ml = 2, lifeLeech = 3, manaLeech = 3 },
			mechanics = {
				{ kind = "charge", id = "i25955_v14_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 5000, climaxType = "vital_surge", healPct = 4, manaPct = 4, effect = CONST_ME_ICETORNADO }
			}
		}
	},
	[25995] = { -- Rod of Carving
		[13] = {
			power = "Talha Esmeralda",
			desc = "[Passivo] +2 ML, +5% Dano Terra | [Ao acertar Terra/Físico: 14% chance] Veneno de 65/s por 3s (50% PvP; Recarga: 1.6s) | [Ao acertar alvo sob Veneno] Dano extra Terra (25% do golpe + 50, máx. 410; 50% PvP; Recarga: 1.8s)",
			stats = { ml = 2, earthPct = 5, poisonChance = 14, poisonDmg = 65 },
			mechanics = {
				{ kind = "cond_exploit", id = "i25995_v13_exp", requires = "poison", pctOfHit = 0.25, baseBonus = 50, maxDmg = 410, icdMs = 1800, dmgType = COMBAT_EARTHDAMAGE, effect = CONST_ME_GREEN_RINGS }
			}
		},
		[14] = {
			power = "Escultura Glacial",
			desc = "[Passivo] +2 ML, +5% Dano Gelo, +8% Dano em alvo com Slow | [Ao acertar] +1 carga (máx. 4, dura 6.5s, mín. 0.8s/carga); na 4ª explode Gelo 3x3 (120 + 1.5x ML; 75% em até 3 monstros; 50% PvP) + -30% Slow (2.6s) (Recarga: 5s)",
			stats = { ml = 2, icePct = 5, ccAmpPct = 8 },
			mechanics = {
				{ kind = "charge", id = "i25995_v14_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 5000, climaxType = "area_slow", baseDmg = 120, scaleStat = "ml", scaleMult = 1.5, slowPct = 30, dmgType = COMBAT_ICEDAMAGE, effect = CONST_ME_ICETORNADO }
			}
		}
	},
	[23721] = { -- The Chiller
		[13] = {
			power = "Orvalho Gelado",
			desc = "[Passivo] +1 ML, +5% Eficácia de Curas, +7% Res. Gelo | [Ao acertar Gelo/Físico: 12% chance] Slow de -26% por 2.6s (Recarga: 1.8s)",
			stats = { ml = 1, healAmpPct = 5, iceResPct = 7, frostSlowChance = 12, frostSlowPct = 26 }
		},
		[14] = {
			power = "Brisa Criogênica",
			desc = "[Passivo] +1 ML, +12 Velocidade, +5% Dano Gelo | [Ao acertar Gelo/Físico: 14% chance] Slow de -28% por 2.6s (Recarga: 1.8s)",
			stats = { ml = 1, speed = 12, icePct = 5, frostSlowChance = 14, frostSlowPct = 28 }
		}
	},
	-- === ARMAS MELEE ===
	[22403] = { -- Umbral Master Slayer
		[17] = {
			power = "Lâmina da Hemorragia",
			desc = "[Passivo] +3 Sword | [Ao acertar Físico: 16% chance] Sangramento de 90/s por 3s (50% PvP; Recarga: 1.6s) | [Ao acertar alvo sob Sangramento] Dano extra Físico (28% do golpe + 55, máx. 460; 50% PvP; Recarga: 1.8s)",
			stats = { sword = 3, bleedChance = 16, bleedDmg = 90 },
			mechanics = {
				{ kind = "cond_exploit", id = "i22403_v17_exp", requires = "bleed", pctOfHit = 0.28, baseBonus = 55, maxDmg = 460, icdMs = 1800, dmgType = COMBAT_PHYSICALDAMAGE, effect = CONST_ME_DRAWBLOOD }
			}
		}
	},
	[30684] = { -- Blade of Destruction
		[17] = {
			power = "Gume da Carnificina",
			desc = "[Passivo] +2 Sword, +4% Chance Crítica | [Ao acertar: 22% chance] Eco após 160ms de 40% do golpe em Físico (máx. 460; 50% PvP; Recarga: 2.4s)",
			stats = { sword = 2, critChance = 4 },
			mechanics = {
				{ kind = "echo_strike", id = "i30684_v17_echo", chance = 22, pctOfHit = 0.4, maxDmg = 460, delayMs = 160, icdMs = 2400, dmgType = COMBAT_PHYSICALDAMAGE, effect = CONST_ME_HITAREA }
			}
		}
	},
	[30685] = { -- Slayer of Destruction
		[17] = {
			power = "Sentença do Carrasco",
			desc = "[Passivo] +3 Sword, +8% Dano em alvo <=40% HP | [HP <=50%] +10% Dano | [Trade-off] +4% Dano Recebido",
			stats = { sword = 3, executePct = 8, lowHpOffPct = 10, berserkTakenPct = 4 }
		}
	},
	[22400] = { -- Umbral Masterblade
		[18] = {
			power = "Lâmina do Juramento",
			desc = "[Passivo] +3 Sword, +2 Shielding | [Ao acertar] Marca Sagrada (+8% dano Holy/Físico no alvo, dura 4s; Recarga: 3.5s)",
			stats = { sword = 3, shielding = 2 },
			mechanics = {
				{ kind = "elemental_mark", id = "i22400_v18_mrk", markKind = "holy", bonusPct = 8, durationSec = 4, icdMs = 3500, effect = CONST_ME_HOLYDAMAGE }
			}
		}
	},
	[32423] = { -- Falcon Longsword
		[17] = {
			power = "Talho da Águia",
			desc = "[Passivo] +3 Sword | [Ao acertar Físico: 16% chance] Sangramento de 95/s por 3s (50% PvP; Recarga: 1.6s) | [Ao abater monstro] +260 HP, +20 Velocidade (3s) (Recarga: 1.5s)",
			stats = { sword = 3, bleedChance = 16, bleedDmg = 95, killHealHp = 260, killHasteSpeed = 20 }
		},
		[18] = {
			power = "Espada da Cruzada",
			desc = "[Passivo] +3 Sword, +3 Shielding | [Melee <=1 SQM] -5% Dano Recebido | [Ao acertar] +1 carga (máx. 4, dura 6.5s, mín. 0.8s/carga); na 4ª cura aliado ferido em 4 SQMs (135 + 1.5x Shielding; 70% solo) (Recarga: 5s)",
			stats = { sword = 3, shielding = 3, boxDefPct = 5 },
			mechanics = {
				{ kind = "charge", id = "i32423_v18_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 5000, climaxType = "heal_pulse", baseDmg = 135, scaleStat = "shielding", scaleMult = 1.5, effect = CONST_ME_HOLYAREA }
			}
		}
	},
	[30886] = { -- Gnome Sword
		[17] = {
			power = "Gume Voltaico",
			desc = "[Passivo] +2 Sword, +3% Chance Crítica | [Ao acertar: 22% chance] Eco após 160ms de 38% do golpe em Energia (máx. 440; 50% PvP; Recarga: 2.3s)",
			stats = { sword = 2, critChance = 3 },
			mechanics = {
				{ kind = "echo_strike", id = "i30886_v17_echo", chance = 22, pctOfHit = 0.38, maxDmg = 440, delayMs = 160, icdMs = 2300, dmgType = COMBAT_ENERGYDAMAGE, effect = CONST_ME_ENERGYHIT }
			}
		},
		[18] = {
			power = "Lâmina Tesla",
			desc = "[Passivo] +2 Sword, +2 Shielding, +7% Dano Energia, +6% Res. Energia | [Ao acertar Energia/Físico: 14% chance] Raio em até 2 monstros (2 SQMs) por 75 Energia (Recarga: 1.6s)",
			stats = { sword = 2, shielding = 2, energyPct = 7, energyResPct = 6, chainShockChance = 14, chainShockDmg = 75 }
		}
	},
	[25416] = { -- Impaler of the Igniter
		[17] = {
			power = "Estocada Cauterizante",
			desc = "[Passivo] +3 Sword | [Ao acertar Fogo/Físico: 16% chance] Queimadura de 75/s por 3s (50% PvP; Recarga: 1.6s) | [Ao acertar alvo sob Queimadura] Dano extra Fogo (26% do golpe + 55, máx. 420; 65% em até 3 monstros 3x3; 50% PvP; Recarga: 1.8s)",
			stats = { sword = 3, burnChance = 16, burnDmg = 75 },
			mechanics = {
				{ kind = "cond_exploit", id = "i25416_v17_exp", requires = "fire", pctOfHit = 0.26, baseBonus = 55, splashRadius = 1, maxDmg = 420, icdMs = 1800, dmgType = COMBAT_FIREDAMAGE, effect = CONST_ME_FIREAREA }
			}
		},
		[18] = {
			power = "Lança Purificadora",
			desc = "[Passivo] +2 Sword, +6% Dano Fogo, +7% Dano em alvo com DoT | [Ao acertar Fogo/Físico: 14% chance] Queimadura de 65/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { sword = 2, firePct = 6, dotAmpPct = 7, burnChance = 14, burnDmg = 65 }
		}
	},
	[2400] = { -- Magic Sword
		[17] = {
			power = "Lâmina da Bravura",
			desc = "[Passivo] +3 Sword, +4% Dano Físico, +4% Dano em alvo <=40% HP | [Ao acertar Físico: 14% chance] Sangramento de 65/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { sword = 3, physicalPct = 4, executePct = 4, bleedChance = 14, bleedDmg = 65 }
		},
		[18] = {
			power = "Fio do Valor",
			desc = "[Passivo] +2 Sword, +2 Shielding, -4% Dano Recebido | [Ao acertar] +1 carga (máx. 4, dura 6.5s, mín. 0.8s/carga); na 4ª gera Barreira de 8% Max HP (máx. 750, dura 4.5s) (Recarga: 5.5s)",
			stats = { sword = 2, shielding = 2, reductionPct = 4 },
			mechanics = {
				{ kind = "charge", id = "i2400_v18_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 5500, climaxType = "barrier", barrierPct = 8, effect = CONST_ME_HOLYDAMAGE }
			}
		}
	},
	[2390] = { -- Magic Longsword
		[18] = {
			power = "Soberania Mágica",
			desc = "[Passivo] +3 Sword, +200 Max HP, +6% Dano Holy | [Ao acertar Físico sem dano secundário] +14% do golpe em dano extra Holy (máx. 260; 50% PvP)",
			stats = { sword = 3, maxHp = 200, holyPct = 6 },
			mechanics = {
				{ kind = "hybrid_split", id = "i2390_v18_hyb", pct = 0.14, maxDmg = 260, fromType = COMBAT_PHYSICALDAMAGE, toType = COMBAT_HOLYDAMAGE }
			}
		}
	},
	[2408] = { -- Warlord Sword
		[17] = {
			power = "Espada do Senhor da Guerra",
			desc = "[Passivo] +3 Sword, +10% Dano Crítico, +12% Pen. Armadura",
			stats = { sword = 3, critDamage = 10, armorPenPct = 12 }
		}
	},
	[6528] = { -- The Avenger
		[18] = {
			power = "Vingadora Sagrada",
			desc = "[Passivo] +3 Sword, +2 Shielding, +4% Dano extra Holy em golpe Físico puro (50% PvP), 4% Reflexão Holy em Melee <=2 SQMs (teto 15% HP; 50% PvP)",
			stats = { sword = 3, shielding = 2, holyProcPct = 4, reflectPct = 4 }
		}
	},
	[8930] = { -- Emerald Sword
		[18] = {
			power = "Gume de Esmeralda",
			desc = "[Passivo] +2 Sword, +6% Eficácia de Curas | [Melee <=1 SQM] -5% Dano Recebido | [Ao acertar com HP <=60%: 25% chance] Restaura +2% Max HP (Recarga: 2.2s)",
			stats = { sword = 2, healAmpPct = 6, boxDefPct = 5 },
			mechanics = {
				{ kind = "vital_leech_proc", id = "i8930_v18_vit", trigger = "hit", chance = 25, hpBelowPct = 60, healPctMaxHp = 2, icdMs = 2200, effect = CONST_ME_MAGIC_GREEN }
			}
		}
	},
	[8931] = { -- The Epiphany
		[18] = {
			power = "Epifania Radiante",
			desc = "[Passivo] +3 Sword, +6% Dano Holy | [Ao acertar] +1 carga (máx. 4, dura 6.5s, mín. 0.8s/carga); na 4ª explode Holy 3x3 (125 + 1.8x Shielding no alvo; 75% em até 3 monstros adjacentes; 50% PvP) (Recarga: 4.8s)",
			stats = { sword = 3, holyPct = 6 },
			mechanics = {
				{ kind = "charge", id = "i8931_v18_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 4800, climaxType = "area_burst", baseDmg = 125, scaleStat = "shielding", scaleMult = 1.8, dmgType = COMBAT_HOLYDAMAGE, effect = CONST_ME_HOLYAREA }
			}
		}
	},
	[8932] = { -- The Calamity
		[17] = {
			power = "Calamidade Sangrenta",
			desc = "[Passivo] +3 Sword, +6% Dano em alvo <=40% HP | [Ao acertar Físico: 14% chance] Sangramento de 80/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { sword = 3, executePct = 6, bleedChance = 14, bleedDmg = 80 }
		}
	},
	[12649] = { -- Blade of Corruption
		[17] = {
			power = "Lâmina da Corrupção",
			desc = "[Passivo] +2 Sword, +8% Dano em alvo com DoT | [Ao acertar Terra/Físico: 16% chance] Veneno de 75/s por 3s (50% PvP; Recarga: 1.6s) | [Ao acertar alvo sob Veneno] Dano extra Terra (24% do golpe + 50, máx. 400; 50% PvP; Recarga: 1.8s)",
			stats = { sword = 2, dotAmpPct = 8, poisonChance = 16, poisonDmg = 75 },
			mechanics = {
				{ kind = "cond_exploit", id = "i12649_v17_exp", requires = "poison", pctOfHit = 0.24, baseBonus = 50, maxDmg = 400, icdMs = 1800, dmgType = COMBAT_EARTHDAMAGE, effect = CONST_ME_GREEN_RINGS }
			}
		}
	},
	[18450] = { -- Crystalline Sword
		[18] = {
			power = "Cristal Templário",
			desc = "[Passivo] +2 Sword, +2 Shielding, -4% Dano Recebido | [Ao atacar com HP <=75%] Barreira de 7% Max HP (teto 15% HP/750, dura 4.5s; Recarga: 8s)",
			stats = { sword = 2, shielding = 2, reductionPct = 4 },
			mechanics = {
				{ kind = "barrier", id = "i18450_v18_bar", trigger = "on_attack", durationMs = 4500, hpBelowPct = 75, pctMaxHp = 7, icdMs = 8000, effect = CONST_ME_MAGIC_BLUE }
			}
		}
	},
	[18465] = { -- Shiny Blade
		[18] = {
			power = "Lâmina Reluzente",
			desc = "[Passivo] +3 Sword, +5% Dano extra Holy em golpe Físico puro (50% PvP), +3% Esquiva (Recarga global 1.2s)",
			stats = { sword = 3, holyProcPct = 5, dodgePct = 3 }
		}
	},
	[7418] = { -- Nightmare Blade
		[17] = {
			power = "Fio do Pesadelo",
			desc = "[Passivo] +2 Sword, +5% Dano em alvo <=40% HP | [Ao acertar Death/Energia/Físico: 15% chance] Maldição de 70/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { sword = 2, executePct = 5, curseChance = 15, curseDmg = 70 }
		}
	},
	[7417] = { -- Runed Sword
		[18] = {
			power = "Espada Rúnica",
			desc = "[Passivo] +2 Sword, +15 Mana/s | [Melee <=1 SQM] -5% Dano Recebido | [Ao usar poção] Barreira de 5% Max HP fora de PZ (máx. 750, dura 4.5s) (Recarga: 8s)",
			stats = { sword = 2, manaRegen = 15, boxDefPct = 5, potionBarrierPct = 5 }
		}
	},
	[7390] = { -- The Justice Seeker
		[18] = {
			power = "Buscadora da Justiça",
			desc = "[Passivo] +3 Sword, +5% Dano Holy, 4% Reflexão Holy em Melee <=2 SQMs (teto 15% HP; 50% PvP) | [Ao acertar] Pulso Vital em aliado ferido a 4 SQMs: cura 110 + 1.4x Shielding (50% solo; Recarga: 4.5s)",
			stats = { sword = 3, holyPct = 5, reflectPct = 4 },
			mechanics = {
				{ kind = "ally_pulse", id = "i7390_v18_pls", trigger = "hit", healBase = 110, scaleStat = "shielding", scaleMult = 1.4, soloFactor = 0.5, radius = 4, icdMs = 4500, effect = CONST_ME_HOLYAREA }
			}
		}
	},
	[7384] = { -- Mystic Blade
		[18] = {
			power = "Lâmina Mística",
			desc = "[Passivo] +2 Sword, +3% Mana Leech, +10% Cura/Mana de Poções | [Ao atacar com Mana <=65%] Restaura +40 Mana (Recarga: 2.2s)",
			stats = { sword = 2, manaLeech = 3, potionAmpPct = 10 },
			mechanics = {
				{ kind = "mana_refund", id = "i7384_v18_mrf", trigger = "attack", maxManaBelowPct = 65, refundMana = 40, icdMs = 2200, effect = CONST_ME_MAGIC_BLUE }
			}
		}
	},
	[7383] = { -- Relic Sword
		[18] = {
			power = "Relíquia Cortante",
			desc = "[Passivo] +2 Sword, +180 Max HP | [HP <=45%] -7% Dano Recebido",
			stats = { sword = 2, maxHp = 180, lowHpDefPct = 7 }
		}
	},
	[2392] = { -- Fire Sword
		[17] = {
			power = "Espada Flamejante",
			desc = "[Passivo] +2 Sword, +5% Dano Fogo | [Ao acertar Fogo/Físico: 16% chance] Queimadura de 70/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { sword = 2, firePct = 5, burnChance = 16, burnDmg = 70 }
		}
	},
	[2396] = { -- Ice Rapier
		[17] = {
			power = "Florete Glacial",
			desc = "[Passivo] +2 Sword, +4% Chance Crítica | [Ao acertar Gelo/Físico: 16% chance] Slow de -28% por 2.6s (Recarga: 1.8s)",
			stats = { sword = 2, critChance = 4, frostSlowChance = 16, frostSlowPct = 28 }
		}
	},
	[2407] = { -- Bright Sword
		[18] = {
			power = "Lâmina Brilhante",
			desc = "[Passivo] +2 Sword, +2 Shielding, +12 Velocidade, +4% Dano extra Holy em golpe Físico puro (50% PvP)",
			stats = { sword = 2, shielding = 2, speed = 12, holyProcPct = 4 }
		}
	},
	[7403] = { -- Berserker
		[17] = {
			power = "Fúria Berserker",
			desc = "[Passivo] +3 Sword, +3% Life Leech | [HP <=50%] +9% Dano | [Trade-off] +4% Dano Recebido",
			stats = { sword = 3, lifeLeech = 3, lowHpOffPct = 9, berserkTakenPct = 4 }
		}
	},
	[7405] = { -- Havoc Blade
		[17] = {
			power = "Devastação de Duas Mãos",
			desc = "[Passivo] +3 Sword, +12% Pen. Armadura | [Ao acertar: 22% chance] Clivagem Físico 3x3 em até 3 monstros por 36% do golpe (máx. 390; Recarga: 1.8s)",
			stats = { sword = 3, armorPenPct = 12 },
			mechanics = {
				{ kind = "cleave_splash", id = "i7405_v17_clv", chance = 22, pctOfHit = 0.36, radius = 1, maxTargets = 3, maxDmg = 390, icdMs = 1800, dmgType = COMBAT_PHYSICALDAMAGE, effect = CONST_ME_GROUNDSHAKER }
			}
		}
	},
	[7416] = { -- Bloody Edge
		[17] = {
			power = "Fio Ensanguentado",
			desc = "[Passivo] +2 Sword, +3% Life Leech | [Ao acertar Físico: 14% chance] Sangramento de 75/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { sword = 2, lifeLeech = 3, bleedChance = 14, bleedDmg = 75 }
		}
	},
	[22399] = { -- Umbral Blade
		[18] = {
			power = "Lâmina Umbral",
			desc = "[Passivo] +2 Sword, +2 Shielding, -4% Dano Recebido, +6% Res. Death",
			stats = { sword = 2, shielding = 2, reductionPct = 4, deathResPct = 6 }
		}
	},
	[25879] = { -- Blade of Mayhem
		[18] = {
			power = "Lâmina da Discórdia",
			desc = "[Passivo] +2 Sword, +3% Chance Crítica, +4% Dano extra Holy em golpe Físico puro (50% PvP) | [Melee <=1 SQM] -5% Dano Recebido",
			stats = { sword = 2, critChance = 3, holyProcPct = 4, boxDefPct = 5 }
		}
	},
	[25919] = { -- Blade of Remedy
		[18] = {
			power = "Lâmina do Remédio",
			desc = "[Passivo] +2 Sword, +3% Life Leech, +6% Eficácia de Curas | [Ao usar poção] +160 HP (Recarga: 8s)",
			stats = { sword = 2, lifeLeech = 3, healAmpPct = 6, potionExtraHp = 160 }
		}
	},
	[25963] = { -- Slayer of Carving
		[17] = {
			power = "Talha Sangrenta",
			desc = "[Passivo] +3 Sword | [Alvo <=1 SQM] +6% Dano | [Ao acertar Físico: 14% chance] Sangramento de 80/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { sword = 3, closeRangePct = 6, bleedChance = 14, bleedDmg = 80 }
		}
	},
	[22409] = { -- Umbral Master Chopper
		[17] = {
			power = "Quebra-Placas",
			desc = "[Passivo] +3 Axe, +14% Pen. Armadura | [Ao acertar: 24% chance] Clivagem Físico 3x3 em até 3 monstros por 36% do golpe (máx. 400; Recarga: 1.8s)",
			stats = { axe = 3, armorPenPct = 14 },
			mechanics = {
				{ kind = "cleave_splash", id = "i22409_v17_clv", chance = 24, pctOfHit = 0.36, radius = 1, maxTargets = 3, maxDmg = 400, icdMs = 1800, dmgType = COMBAT_PHYSICALDAMAGE, effect = CONST_ME_GROUNDSHAKER }
			}
		}
	},
	[30686] = { -- Axe of Destruction
		[17] = {
			power = "Fúria Retalhadora",
			desc = "[Passivo] +2 Axe, +10% Dano Crítico | [Ao acertar] +1 carga (máx. 4, dura 6.5s, mín. 0.8s/carga); na 4ª explode Físico 3x3 (125 + 1.5x Melee no alvo; 75% em até 3 monstros adjacentes; 50% PvP) (Recarga: 5s) | [Ao acertar: 25% chance] Restaura +2% Max HP (Recarga: 2s)",
			stats = { axe = 2, critDamage = 10 },
			mechanics = {
				{ kind = "charge", id = "i30686_v17_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 5000, climaxType = "area_burst", baseDmg = 125, scaleStat = "melee", scaleMult = 1.5, dmgType = COMBAT_PHYSICALDAMAGE, effect = CONST_ME_DRAWBLOOD },
				{ kind = "vital_leech_proc", id = "i30686_v17_vit", trigger = "hit", chance = 25, hpBelowPct = 100, healPctMaxHp = 2, icdMs = 2000, effect = CONST_ME_MAGIC_RED }
			}
		}
	},
	[30687] = { -- Chopper of Destruction
		[17] = {
			power = "Fenda Abissal",
			desc = "[Passivo] +3 Axe, +12% Pen. Armadura | [Alvo <=1 SQM] +8% Dano | [Ao acertar Físico: 14% chance] Sangramento de 80/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { axe = 3, armorPenPct = 12, closeRangePct = 8, bleedChance = 14, bleedDmg = 80 }
		}
	},
	[22406] = { -- Umbral Master Axe
		[18] = {
			power = "Machado do Vigia",
			desc = "[Passivo] +3 Axe, +2 Shielding | [Ao atacar] Barreira de 7% Max HP (teto 15% HP/750, dura 4.5s; Recarga: 8s)",
			stats = { axe = 3, shielding = 2 },
			mechanics = {
				{ kind = "barrier", id = "i22406_v18_bar", trigger = "on_attack", durationMs = 4500, pctMaxHp = 7, icdMs = 8000, effect = CONST_ME_HOLYDAMAGE }
			}
		}
	},
	[32424] = { -- Falcon Battleaxe
		[17] = {
			power = "Alabarda Tempestuosa",
			desc = "[Passivo] +3 Axe, +8% Dano Energia | [Ao acertar Energia/Físico: 14% chance] Raio em até 2 monstros (2 SQMs) por 85 Energia (Recarga: 1.6s) | [Ao acertar: 20% chance] Eco após 160ms de 40% do golpe em Energia (máx. 440; 50% PvP; Recarga: 2.4s)",
			stats = { axe = 3, energyPct = 8, chainShockChance = 14, chainShockDmg = 85 },
			mechanics = {
				{ kind = "echo_strike", id = "i32424_v17_echo", chance = 20, pctOfHit = 0.4, maxDmg = 440, delayMs = 160, icdMs = 2400, dmgType = COMBAT_ENERGYDAMAGE, effect = CONST_ME_ENERGYHIT }
			}
		},
		[18] = {
			power = "Alabarda do Relâmpago",
			desc = "[Passivo] +3 Axe, +3 Shielding, +7% Dano Energia | [Melee <=1 SQM] -4% Dano Recebido | [Ao acertar Energia/Físico: 14% chance] Raio em até 2 monstros (2 SQMs) por 80 Energia (Recarga: 1.6s)",
			stats = { axe = 3, shielding = 3, energyPct = 7, boxDefPct = 4, chainShockChance = 14, chainShockDmg = 80 }
		}
	},
	[25383] = { -- Rift Lance
		[17] = {
			power = "Lança da Ruptura",
			desc = "[Passivo] +3 Axe | [Ao acertar Físico: 16% chance] Sangramento de 85/s por 3s (50% PvP; Recarga: 1.6s) | [Ao acertar alvo sob Sangramento] Dano extra Físico (30% do golpe + 55, máx. 440; 50% PvP; Recarga: 2s)",
			stats = { axe = 3, bleedChance = 16, bleedDmg = 85 },
			mechanics = {
				{ kind = "cond_exploit", id = "i25383_v17_exp", requires = "bleed", pctOfHit = 0.3, baseBonus = 55, maxDmg = 440, icdMs = 2000, dmgType = COMBAT_PHYSICALDAMAGE, effect = CONST_ME_DRAWBLOOD }
			}
		}
	},
	[8924] = { -- Hellforged Axe
		[17] = {
			power = "Forja do Abismo",
			desc = "[Passivo] +3 Axe, +5% Dano Fogo | [Ao acertar Fogo/Físico: 14% chance] Queimadura de 70/s por 3s (50% PvP; Recarga: 1.6s) | [Ao acertar alvo sob Queimadura] Dano extra Fogo (25% do golpe + 50, máx. 410; 50% PvP; Recarga: 2s)",
			stats = { axe = 3, firePct = 5, burnChance = 14, burnDmg = 70 },
			mechanics = {
				{ kind = "cond_exploit", id = "i8924_v17_exp", requires = "fire", pctOfHit = 0.25, baseBonus = 50, maxDmg = 410, icdMs = 2000, dmgType = COMBAT_FIREDAMAGE, effect = CONST_ME_FIREAREA }
			}
		}
	},
	[8925] = { -- Solar Axe
		[18] = {
			power = "Chama Solar",
			desc = "[Passivo] +3 Axe, +6% Eficácia de Curas | [Ao acertar Físico sem dano secundário] +14% do golpe em dano extra Holy (máx. 260; 50% PvP)",
			stats = { axe = 3, healAmpPct = 6 },
			mechanics = {
				{ kind = "hybrid_split", id = "i8925_v18_hyb", pct = 0.14, maxDmg = 260, fromType = COMBAT_PHYSICALDAMAGE, toType = COMBAT_HOLYDAMAGE }
			}
		}
	},
	[2431] = { -- Stonecutter Axe
		[17] = {
			power = "Talha-Pedra Implacável",
			desc = "[Passivo] +3 Axe, +14% Pen. Armadura | [Alvo <=1 SQM] +6% Dano",
			stats = { axe = 3, armorPenPct = 14, closeRangePct = 6 }
		},
		[18] = {
			power = "Quebra-Rocha Templário",
			desc = "[Passivo] +3 Axe, +2 Shielding, +10% Pen. Armadura | [Melee <=1 SQM] -5% Dano Recebido",
			stats = { axe = 3, shielding = 2, armorPenPct = 10, boxDefPct = 5 }
		}
	},
	[8926] = { -- Demonwing Axe
		[17] = {
			power = "Asa Demoníaca",
			desc = "[Passivo] +3 Axe, +7% Dano em alvo <=40% HP | [HP <=50%] +8% Dano | [Trade-off] +4% Dano Recebido",
			stats = { axe = 3, executePct = 7, lowHpOffPct = 8, berserkTakenPct = 4 }
		},
		[18] = {
			power = "Lâmina do Abismo Sagrado",
			desc = "[Passivo] +2 Axe, 4% Reflexão Holy em Melee <=2 SQMs (teto 15% HP; 50% PvP), +7% Res. Fogo, +7% Res. Death",
			stats = { axe = 2, reflectPct = 4, fireResPct = 7, deathResPct = 7 }
		}
	},
	[18451] = { -- Crystalline Axe
		[17] = {
			power = "Fio Cristalino",
			desc = "[Passivo] +3 Axe, +4% Chance Crítica, +10% Pen. Armadura",
			stats = { axe = 3, critChance = 4, armorPenPct = 10 }
		},
		[18] = {
			power = "Machado Refratário",
			desc = "[Passivo] +2 Axe, +2 Shielding, -4% Dano Recebido, +3% Esquiva (Recarga global 1.2s)",
			stats = { axe = 2, shielding = 2, reductionPct = 4, dodgePct = 3 }
		}
	},
	[2415] = { -- Great Axe
		[17] = {
			power = "Grande Machado de Guerra",
			desc = "[Passivo] +3 Axe, +9% Dano Crítico, +13% Pen. Armadura",
			stats = { axe = 3, critDamage = 9, armorPenPct = 13 }
		}
	},
	[6553] = { -- Ruthless Axe
		[17] = {
			power = "Machado Implacável",
			desc = "[Passivo] +3 Axe, +6% Dano em alvo <=40% HP | [Ao acertar Físico: 15% chance] Sangramento de 80/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { axe = 3, executePct = 6, bleedChance = 15, bleedDmg = 80 }
		}
	},
	[7453] = { -- Executioner
		[17] = {
			power = "Sentença do Executor",
			desc = "[Passivo] +3 Axe, +8% Dano em alvo <=40% HP | [Ao abater monstro] +220 HP (Recarga: 1.5s)",
			stats = { axe = 3, executePct = 8, killHealHp = 220 }
		}
	},
	[7435] = { -- Impaler
		[17] = {
			power = "Empalador Brutal",
			desc = "[Passivo] +2 Axe, +12% Pen. Armadura | [Ao acertar Físico: 14% chance] Sangramento de 75/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { axe = 2, armorPenPct = 12, bleedChance = 14, bleedDmg = 75 }
		}
	},
	[7433] = { -- Ravenwing
		[17] = {
			power = "Asa do Corvo",
			desc = "[Passivo] +2 Axe, +15 Velocidade, +4% Esquiva (Recarga global 1.2s) | [Ao abater monstro] +22 Velocidade (3s) (Recarga: 1.5s)",
			stats = { axe = 2, speed = 15, dodgePct = 4, killHasteSpeed = 22 }
		}
	},
	[2443] = { -- Ravager's Axe
		[17] = {
			power = "Fúria do Saqueador",
			desc = "[Passivo] +3 Axe, +3% Life Leech | [Alvo <=1 SQM] +7% Dano",
			stats = { axe = 3, lifeLeech = 3, closeRangePct = 7 }
		}
	},
	[2432] = { -- Fire Axe
		[17] = {
			power = "Machado Incendiário",
			desc = "[Passivo] +2 Axe, +5% Dano Fogo | [Ao acertar Fogo/Físico: 16% chance] Queimadura de 70/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { axe = 2, firePct = 5, burnChance = 16, burnDmg = 70 }
		}
	},
	[23547] = { -- Execowtioner Axe
		[17] = {
			power = "Machado do Carrasco",
			desc = "[Passivo] +3 Axe, +8% Dano Crítico, +6% Dano em alvo <=40% HP",
			stats = { axe = 3, critDamage = 8, executePct = 6 }
		}
	},
	[25415] = { -- Plague Bite
		[17] = {
			power = "Mordida Pestilenta",
			desc = "[Passivo] +2 Axe, +5% Dano Terra, +7% Dano em alvo com DoT | [Ao acertar Terra/Físico: 16% chance] Veneno de 70/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { axe = 2, earthPct = 5, dotAmpPct = 7, poisonChance = 16, poisonDmg = 70 }
		}
	},
	[7434] = { -- Royal Axe
		[18] = {
			power = "Machado da Coroa Real",
			desc = "[Passivo] +3 Axe, +2 Shielding, +180 Max HP, +4% Dano extra Holy em golpe Físico puro (50% PvP)",
			stats = { axe = 3, shielding = 2, maxHp = 180, holyProcPct = 4 }
		}
	},
	[7455] = { -- Mythril Axe
		[18] = {
			power = "Machado de Mithril",
			desc = "[Passivo] +3 Axe, -4% Dano Recebido, +6% Res. Física",
			stats = { axe = 3, reductionPct = 4, physResPct = 6 }
		}
	},
	[15404] = { -- Deepling Axe
		[18] = {
			power = "Machado Abissal",
			desc = "[Passivo] +2 Axe, +2 Shielding, +6% Dano em alvo com Slow | [Ao acertar Gelo/Físico: 15% chance] Slow de -28% por 2.6s (Recarga: 1.8s)",
			stats = { axe = 2, shielding = 2, ccAmpPct = 6, frostSlowChance = 15, frostSlowPct = 28 }
		}
	},
	[15492] = { -- Hive Scythe
		[18] = {
			power = "Foice da Colmeia",
			desc = "[Passivo] +2 Axe, +5% Eficácia de Curas | [Melee <=1 SQM] -5% Dano Recebido | [Ao acertar Terra/Físico: 14% chance] Veneno de 60/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { axe = 2, healAmpPct = 5, boxDefPct = 5, poisonChance = 14, poisonDmg = 60 }
		}
	},
	[7420] = { -- Reaper's Axe
		[18] = {
			power = "Foice do Ceifador",
			desc = "[Passivo] +2 Axe, +3% Life Leech | [HP <=45%] -8% Dano Recebido",
			stats = { axe = 2, lifeLeech = 3, lowHpDefPct = 8 }
		}
	},
	[2414] = { -- Dragon Lance
		[18] = {
			power = "Lança do Dragão",
			desc = "[Passivo] +2 Axe, 5% Reflexão Holy em Melee <=2 SQMs (teto 15% HP; 50% PvP), +8% Res. Fogo",
			stats = { axe = 2, reflectPct = 5, fireResPct = 8 }
		}
	},
	[7411] = { -- Ornamented Axe
		[18] = {
			power = "Machado Ornamentado",
			desc = "[Passivo] +2 Axe, +3 Shielding, +12% Cura/Mana de Poções",
			stats = { axe = 2, shielding = 3, potionAmpPct = 12 }
		}
	},
	[7436] = { -- Angelic Axe
		[18] = {
			power = "Machado Angelical",
			desc = "[Passivo] +2 Axe, +6% Eficácia de Curas, +6% Dano Holy | [Ao acertar] Pulso Vital em aliado ferido a 4 SQMs: cura 115 + 1.4x Shielding (50% solo; Recarga: 4.5s)",
			stats = { axe = 2, healAmpPct = 6, holyPct = 6 },
			mechanics = {
				{ kind = "ally_pulse", id = "i7436_v18_pls", trigger = "hit", healBase = 115, scaleStat = "shielding", scaleMult = 1.4, soloFactor = 0.5, radius = 4, icdMs = 4500, effect = CONST_ME_HOLYAREA }
			}
		}
	},
	[25881] = { -- Axe of Mayhem
		[18] = {
			power = "Machado do Caos",
			desc = "[Passivo] +2 Axe, +3% Chance Crítica, +4% Dano extra Holy em golpe Físico puro (50% PvP), 4% Reflexão Holy em Melee <=2 SQMs (teto 15% HP; 50% PvP)",
			stats = { axe = 2, critChance = 3, holyProcPct = 4, reflectPct = 4 }
		}
	},
	[25927] = { -- Axe of Remedy
		[18] = {
			power = "Machado do Remédio",
			desc = "[Passivo] +2 Axe, +3% Life Leech | [Ao usar poção] +170 HP, Barreira de 5% Max HP fora de PZ (máx. 750, dura 4.5s) (Recarga: 8s)",
			stats = { axe = 2, lifeLeech = 3, potionExtraHp = 170, potionBarrierPct = 5 }
		}
	},
	[25967] = { -- Axe of Carving
		[18] = {
			power = "Machado Talhado",
			desc = "[Passivo] +3 Axe, +2 Shielding | [Ao acertar] +1 carga (máx. 4, dura 6.5s, mín. 0.8s/carga); na 4ª gera Barreira de 8% Max HP (máx. 750, dura 4.5s) (Recarga: 5.5s)",
			stats = { axe = 3, shielding = 2 },
			mechanics = {
				{ kind = "charge", id = "i25967_v18_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 5500, climaxType = "barrier", barrierPct = 8, effect = CONST_ME_HOLYDAMAGE }
			}
		}
	},
	[22415] = { -- Umbral Master Hammer
		[17] = {
			power = "Esmaga-Crânios",
			desc = "[Passivo] +3 Club, +14% Pen. Armadura, +10% Dano em alvo com Slow | [Ao acertar Gelo/Físico: 18% chance] Slow de -30% por 2.6s (Recarga: 1.8s)",
			stats = { club = 3, armorPenPct = 14, ccAmpPct = 10, frostSlowChance = 18, frostSlowPct = 30 }
		}
	},
	[30688] = { -- Mace of Destruction
		[17] = {
			power = "Martelo Sanguíneo",
			desc = "[Passivo] +2 Club, +3% Life Leech | [Ao acertar: 28% chance] Restaura +3% Max HP (Recarga: 2s)",
			stats = { club = 2, lifeLeech = 3 },
			mechanics = {
				{ kind = "vital_leech_proc", id = "i30688_v17_vit", trigger = "hit", chance = 28, hpBelowPct = 100, healPctMaxHp = 3, icdMs = 2000, effect = CONST_ME_MAGIC_RED }
			}
		}
	},
	[30689] = { -- Hammer of Destruction
		[17] = {
			power = "Abalo Sísmico",
			desc = "[Passivo] +3 Club, +15% Pen. Armadura | [Ao acertar Gelo/Físico: 14% chance] Slow de -28% por 2.6s (Recarga: 1.8s) | [Ao acertar: 22% chance] Clivagem Físico 3x3 em até 3 monstros por 36% do golpe (máx. 410; Recarga: 1.8s)",
			stats = { club = 3, armorPenPct = 15, frostSlowChance = 14, frostSlowPct = 28 },
			mechanics = {
				{ kind = "cleave_splash", id = "i30689_v17_clv", chance = 22, pctOfHit = 0.36, radius = 1, maxTargets = 3, maxDmg = 410, icdMs = 1800, dmgType = COMBAT_PHYSICALDAMAGE, effect = CONST_ME_GROUNDSHAKER }
			}
		}
	},
	[22412] = { -- Umbral Master Mace
		[18] = {
			power = "Veredito Sagrado",
			desc = "[Passivo] +3 Club, +8% Dano Holy | [Ao acertar Físico sem dano secundário] +14% do golpe em dano extra Holy (máx. 260; 50% PvP)",
			stats = { club = 3, holyPct = 8 },
			mechanics = {
				{ kind = "hybrid_split", id = "i22412_v18_hyb", pct = 0.14, maxDmg = 260, fromType = COMBAT_PHYSICALDAMAGE, toType = COMBAT_HOLYDAMAGE }
			}
		}
	},
	[32425] = { -- Falcon Mace
		[17] = {
			power = "Impacto Voltaico",
			desc = "[Passivo] +2 Club, +10% Pen. Armadura | [Ao acertar alvo sob Slow] Dano extra Energia (26% do golpe + 55, máx. 420; 50% PvP; Recarga: 1.8s)",
			stats = { club = 2, armorPenPct = 10 },
			mechanics = {
				{ kind = "cond_exploit", id = "i32425_v17_exp", requires = "slow", pctOfHit = 0.26, baseBonus = 55, maxDmg = 420, icdMs = 1800, dmgType = COMBAT_ENERGYDAMAGE, effect = CONST_ME_ENERGYHIT }
			}
		},
		[18] = {
			power = "Maça do Templário",
			desc = "[Passivo] +3 Club, -3% Dano Recebido | [Ao acertar] +1 carga (máx. 3, dura 7s, mín. 0.9s/carga); na 3ª gera Barreira de 8% Max HP (máx. 750, dura 4.5s) (Recarga: 5.5s)",
			stats = { club = 3, reductionPct = 3 },
			mechanics = {
				{ kind = "charge", id = "i32425_v18_chg", trigger = "hit", maxStacks = 3, stackIcdMs = 900, durationMs = 7000, climaxIcdMs = 5500, climaxType = "barrier", barrierPct = 8, effect = CONST_ME_HOLYDAMAGE }
			}
		}
	},
	[7431] = { -- Demonbone
		[17] = {
			power = "Porrete Demoníaco",
			desc = "[Passivo] +3 Club, +4% Life Leech | [HP <=50%] +9% Dano",
			stats = { club = 3, lifeLeech = 4, lowHpOffPct = 9 }
		},
		[18] = {
			power = "Osso Profano",
			desc = "[Passivo] +3 Club, +10% Pen. Armadura | [Ao sofrer golpe com HP <=55%: 28% chance] Restaura +3% Max HP (Recarga: 2.2s)",
			stats = { club = 3, armorPenPct = 10 },
			mechanics = {
				{ kind = "vital_leech_proc", id = "i7431_v18_vit", trigger = "hurt", chance = 28, hpBelowPct = 55, healPctMaxHp = 3, icdMs = 2200, effect = CONST_ME_MAGIC_RED }
			}
		}
	},
	[15414] = { -- Ornate Mace
		[18] = {
			power = "Maça Consagrada",
			desc = "[Passivo] +3 Club, +20% Cura/Mana de Poções | [Melee <=1 SQM] -4% Dano Recebido | [Ao usar poção] +120 HP (Recarga: 8s)",
			stats = { club = 3, potionAmpPct = 20, boxDefPct = 4, potionExtraHp = 120 }
		}
	},
	[2421] = { -- Thunder Hammer
		[17] = {
			power = "Fúria do Trovão",
			desc = "[Passivo] +3 Club, +6% Dano Energia | [Ao acertar Energia/Físico: 15% chance] Raio em até 2 monstros (2 SQMs) por 80 Energia (Recarga: 1.6s)",
			stats = { club = 3, energyPct = 6, chainShockChance = 15, chainShockDmg = 80 }
		},
		[18] = {
			power = "Martelo Tempestuoso",
			desc = "[Passivo] +3 Club, +2 Shielding, +7% Res. Energia | [Ao acertar Energia/Físico: 14% chance] Raio em até 2 monstros (2 SQMs) por 75 Energia (Recarga: 1.6s)",
			stats = { club = 3, shielding = 2, energyResPct = 7, chainShockChance = 14, chainShockDmg = 75 }
		}
	},
	[8928] = { -- Obsidian Truncheon
		[17] = {
			power = "Porrete de Obsidiana",
			desc = "[Passivo] +3 Club, +8% Dano Crítico, +12% Pen. Armadura",
			stats = { club = 3, critDamage = 8, armorPenPct = 12 }
		},
		[18] = {
			power = "Bastão de Obsidiana",
			desc = "[Passivo] +3 Club, +6% Res. Física | [Melee <=1 SQM] -5% Dano Recebido",
			stats = { club = 3, boxDefPct = 5, physResPct = 6 }
		}
	},
	[8927] = { -- Dark Trinity Mace
		[18] = {
			power = "Maça da Trindade",
			desc = "[Passivo] +3 Club, +6% Eficácia de Curas, +5% Dano Holy, +4% Dano extra Holy em golpe Físico puro (50% PvP)",
			stats = { club = 3, healAmpPct = 6, holyPct = 5, holyProcPct = 4 }
		}
	},
	[8929] = { -- The Stomper
		[17] = {
			power = "Esmagador Implacável",
			desc = "[Passivo] +3 Club, +13% Pen. Armadura | [Ao acertar] +1 carga (máx. 4, dura 6.5s, mín. 0.8s/carga); na 4ª explode Físico 3x3 (125 + 1.5x Melee; 75% em até 3 monstros; 50% PvP) + -30% Slow (2.6s) (Recarga: 5s)",
			stats = { club = 3, armorPenPct = 13 },
			mechanics = {
				{ kind = "charge", id = "i8929_v17_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 5000, climaxType = "area_slow", baseDmg = 125, scaleStat = "melee", scaleMult = 1.5, slowPct = 30, dmgType = COMBAT_PHYSICALDAMAGE, effect = CONST_ME_GROUNDSHAKER }
			}
		}
	},
	[7423] = { -- Skullcrusher
		[17] = {
			power = "Quebra-Ossos",
			desc = "[Passivo] +3 Club, +3% Chance Crítica, +6% Dano em alvo <=40% HP | [Ao acertar Físico: 12% chance] Sangramento de 75/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { club = 3, critChance = 3, executePct = 6, bleedChance = 12, bleedDmg = 75 }
		}
	},
	[7450] = { -- Hammer of Prophecy
		[18] = {
			power = "Martelo da Profecia",
			desc = "[Passivo] +3 Club, +6% Dano Holy | [Ao acertar] Marca Sagrada (+8% dano Holy/Físico no alvo, dura 4s; Recarga: 3.5s)",
			stats = { club = 3, holyPct = 6 },
			mechanics = {
				{ kind = "elemental_mark", id = "i7450_v18_mrk", markKind = "holy", bonusPct = 8, durationSec = 4, icdMs = 3500, effect = CONST_ME_HOLYDAMAGE }
			}
		}
	},
	[2453] = { -- Arcane Staff
		[18] = {
			power = "Cajado Arcano",
			desc = "[Passivo] +2 Club, +18 Mana/s, +3% Mana Leech | [Ao usar poção] +120 Mana (Recarga: 8s)",
			stats = { club = 2, manaRegen = 18, manaLeech = 3, potionExtraMana = 120 }
		}
	},
	[7429] = { -- Blessed Sceptre
		[18] = {
			power = "Cetro Abençoado",
			desc = "[Passivo] +3 Club, +7% Eficácia de Curas | [Ao acertar] Pulso Vital em aliado ferido a 4 SQMs: cura 120 + 1.5x Shielding (50% solo; Recarga: 4.5s)",
			stats = { club = 3, healAmpPct = 7 },
			mechanics = {
				{ kind = "ally_pulse", id = "i7429_v18_pls", trigger = "hit", healBase = 120, scaleStat = "shielding", scaleMult = 1.5, soloFactor = 0.5, radius = 4, icdMs = 4500, effect = CONST_ME_HOLYAREA }
			}
		}
	},
	[2452] = { -- Heavy Mace
		[17] = {
			power = "Clava Pesada",
			desc = "[Passivo] +3 Club, +10% Pen. Armadura | [Alvo <=1 SQM] +8% Dano",
			stats = { club = 3, armorPenPct = 10, closeRangePct = 8 }
		}
	},
	[2444] = { -- Hammer of Wrath
		[17] = {
			power = "Martelo da Ira",
			desc = "[Passivo] +3 Club, +8% Dano Crítico | [HP <=50%] +9% Dano | [Trade-off] +4% Dano Recebido",
			stats = { club = 3, critDamage = 8, lowHpOffPct = 9, berserkTakenPct = 4 }
		}
	},
	[18452] = { -- Mycological Mace
		[18] = {
			power = "Maça Micológica",
			desc = "[Passivo] +2 Club, +180 Max HP, +7% Res. Terra | [Ao acertar Terra/Físico: 14% chance] Veneno de 65/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { club = 2, maxHp = 180, earthResPct = 7, poisonChance = 14, poisonDmg = 65 }
		}
	},
	[25418] = { -- Maimer
		[17] = {
			power = "Mutilador Brutal",
			desc = "[Passivo] +3 Club, +3% Life Leech | [Ao acertar Físico: 15% chance] Sangramento de 85/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { club = 3, lifeLeech = 3, bleedChance = 15, bleedDmg = 85 }
		}
	},
	[7422] = { -- Jade Hammer
		[18] = {
			power = "Martelo de Jade",
			desc = "[Passivo] +2 Club, +12% Cura/Mana de Poções, +6% Eficácia de Curas | [Ao usar poção] limpa 1 debuff (DoT/Slow) (Recarga: 8s)",
			stats = { club = 2, potionAmpPct = 12, healAmpPct = 6, potionCleanse = true }
		}
	},
	[7421] = { -- Onyx Flail
		[17] = {
			power = "Mangual de Ônix",
			desc = "[Passivo] +2 Club, +4% Chance Crítica, +4% Dano Death | [Ao acertar: 20% chance] Eco após 160ms de 36% do golpe em Físico (máx. 420; 50% PvP; Recarga: 2.4s)",
			stats = { club = 2, critChance = 4, deathPct = 4 },
			mechanics = {
				{ kind = "echo_strike", id = "i7421_v17_echo", chance = 20, pctOfHit = 0.36, maxDmg = 420, delayMs = 160, icdMs = 2400, dmgType = COMBAT_PHYSICALDAMAGE, effect = CONST_ME_HITAREA }
			}
		}
	},
	[7415] = { -- Cranial Basher
		[17] = {
			power = "Esmagador Craniano",
			desc = "[Passivo] +2 Club, +8% Dano em alvo com Slow | [Ao acertar Gelo/Físico: 16% chance] Slow de -28% por 2.6s (Recarga: 1.8s)",
			stats = { club = 2, ccAmpPct = 8, frostSlowChance = 16, frostSlowPct = 28 }
		}
	},
	[12648] = { -- Snake God's Sceptre
		[17] = {
			power = "Cetro da Serpente",
			desc = "[Passivo] +2 Club, +7% Dano em alvo com DoT | [Ao acertar Terra/Físico: 16% chance] Veneno de 70/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { club = 2, dotAmpPct = 7, poisonChance = 16, poisonDmg = 70 }
		}
	},
	[23549] = { -- Glooth Club
		[18] = {
			power = "Clava de Glooth",
			desc = "[Passivo] +2 Club, +5% Dano Terra | [Melee <=1 SQM] -5% Dano Recebido | [Ao usar poção] +180 HP (Recarga: 8s)",
			stats = { club = 2, earthPct = 5, boxDefPct = 5, potionExtraHp = 180 }
		}
	},
	[23590] = { -- One Hit Wonder
		[17] = {
			power = "Golpe Único",
			desc = "[Passivo] +3 Club, +12% Dano Crítico | [Trade-off] +3% Dano Recebido",
			stats = { club = 3, critDamage = 12, berserkTakenPct = 3 }
		}
	},
	[22414] = { -- Umbral Hammer
		[18] = {
			power = "Martelo Umbral",
			desc = "[Passivo] +2 Club, +2 Shielding, -4% Dano Recebido | [HP <=45%] -6% Dano Recebido",
			stats = { club = 2, shielding = 2, reductionPct = 4, lowHpDefPct = 6 }
		}
	},
	[25883] = { -- Mace of Mayhem
		[18] = {
			power = "Maça do Caos",
			desc = "[Passivo] +2 Club, +4% Dano extra Holy em golpe Físico puro (50% PvP), 5% Reflexão Holy em Melee <=2 SQMs (teto 15% HP; 50% PvP)",
			stats = { club = 2, holyProcPct = 4, reflectPct = 5 }
		}
	},
	[25935] = { -- Mace of Remedy
		[18] = {
			power = "Maça do Remédio",
			desc = "[Passivo] +2 Club, +3% Life Leech, +6% Eficácia de Curas | [Ao usar poção] +150 HP (Recarga: 8s)",
			stats = { club = 2, lifeLeech = 3, healAmpPct = 6, potionExtraHp = 150 }
		}
	},
	[25939] = { -- Hammer of Remedy
		[18] = {
			power = "Martelo do Remédio",
			desc = "[Passivo] +3 Club, +220 Max HP | [Ao acertar] +1 carga (máx. 4, dura 6.5s, mín. 0.8s/carga); na 4ª restaura 4% Max HP e 3% Max Mana (Recarga: 5s)",
			stats = { club = 3, maxHp = 220 },
			mechanics = {
				{ kind = "charge", id = "i25939_v18_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 5000, climaxType = "vital_surge", healPct = 4, manaPct = 3, effect = CONST_ME_MAGIC_GREEN }
			}
		}
	},
	[25975] = { -- Mace of Carving
		[18] = {
			power = "Maça Talhada",
			desc = "[Passivo] +2 Club, +3 Shielding, +6% Res. Holy | [Melee <=1 SQM] -5% Dano Recebido",
			stats = { club = 2, shielding = 3, boxDefPct = 5, holyResPct = 6 }
		}
	},
	-- === ARCOS & MUNICOES ===
	[22418] = { -- Umbral Master Bow
		[15] = {
			power = "Saraivada Solar",
			desc = "[Passivo] +3 Distance, +5% Dano extra Holy em golpe Físico puro (50% PvP) | [Ao acertar] +1 carga (máx. 4, dura 6.5s, mín. 0.8s/carga); na 4ª explode Holy 3x3 (130 + 1.5x Distance no alvo; 75% em até 3 monstros adjacentes; 50% PvP) (Recarga: 5s)",
			stats = { distance = 3, holyProcPct = 5 },
			mechanics = {
				{ kind = "charge", id = "i22418_v15_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 5000, climaxType = "area_burst", baseDmg = 130, scaleStat = "distance", scaleMult = 1.5, dmgType = COMBAT_HOLYDAMAGE, effect = CONST_ME_HOLYAREA }
			}
		}
	},
	[22421] = { -- Umbral Master Crossbow
		[15] = {
			power = "Balestra do Julgamento",
			desc = "[Passivo] +3 Distance, +8% Dano Crítico, +12% Pen. Armadura | [Alvo >=4 SQMs] +9% Dano",
			stats = { distance = 3, critDamage = 8, armorPenPct = 12, sniperPct = 9 }
		}
	},
	[8854] = { -- Warsinger Bow
		[15] = {
			power = "Cântico da Precisão",
			desc = "[Passivo] +3 Distance, +5% Dano Holy | [Ao acertar: 22% chance] Eco após 150ms de 42% do golpe em Holy (máx. 460; 50% PvP; Recarga: 2.3s)",
			stats = { distance = 3, holyPct = 5 },
			mechanics = {
				{ kind = "echo_strike", id = "i8854_v15_echo", chance = 22, pctOfHit = 0.42, maxDmg = 460, delayMs = 150, icdMs = 2300, dmgType = COMBAT_HOLYDAMAGE, effect = CONST_ME_HOLYDAMAGE, distEffect = CONST_ANI_HOLY }
			}
		}
	},
	[30690] = { -- Bow of Destruction
		[16] = {
			power = "Arco do Bastião",
			desc = "[Passivo] +2 Distance | [Melee <=1 SQM] -4% Dano Recebido | [Ao acertar] +1 carga (máx. 3, dura 6.5s, mín. 0.9s/carga); na 3ª gera Barreira de 8% Max HP (máx. 750, dura 4.5s) (Recarga: 5.5s)",
			stats = { distance = 2, boxDefPct = 4 },
			mechanics = {
				{ kind = "charge", id = "i30690_v16_chg", trigger = "hit", maxStacks = 3, stackIcdMs = 900, durationMs = 6500, climaxIcdMs = 5500, climaxType = "barrier", barrierPct = 8, effect = CONST_ME_HOLYDAMAGE }
			}
		}
	},
	[30691] = { -- Crossbow of Destruction
		[16] = {
			power = "Disparo Quebra-Linha",
			desc = "[Passivo] +2 Distance, +14% Pen. Armadura, +5% Dano em alvo <=40% HP | [Alvo <=1 SQM] +8% Dano",
			stats = { distance = 2, armorPenPct = 14, executePct = 5, closeRangePct = 8 }
		}
	},
	[32418] = { -- Falcon Bow
		[15] = {
			power = "Olho Celestial",
			desc = "[Passivo] +3 Distance, +10% Pen. Armadura | [Ao acertar: 22% chance] Ricochete Holy em até 2 monstro(s) a 2 SQMs por 40% do golpe (máx. 360; Recarga: 1.7s)",
			stats = { distance = 3, armorPenPct = 10 },
			mechanics = {
				{ kind = "ricochet", id = "i32418_v15_ric", chance = 22, pctOfHit = 0.4, radius = 2, maxTargets = 2, maxDmg = 360, icdMs = 1700, dmgType = COMBAT_HOLYDAMAGE, effect = CONST_ME_HOLYDAMAGE, distEffect = CONST_ANI_HOLY }
			}
		},
		[16] = {
			power = "Arco da Cidadela",
			desc = "[Passivo] +3 Distance, -3% Dano Recebido | [Ao acertar] Marca Sagrada (+8% dano Holy/Físico no alvo, dura 4s; Recarga: 3.5s) | [Ao acertar: 25% chance] Restaura +2% Max HP (Recarga: 2.2s)",
			stats = { distance = 3, reductionPct = 3 },
			mechanics = {
				{ kind = "elemental_mark", id = "i32418_v16_mrk", markKind = "holy", bonusPct = 8, durationSec = 4, icdMs = 3500, effect = CONST_ME_HOLYDAMAGE },
				{ kind = "vital_leech_proc", id = "i32418_v16_vit", trigger = "hit", chance = 25, hpBelowPct = 100, healPctMaxHp = 2, icdMs = 2200, effect = CONST_ME_MAGIC_GREEN }
			}
		}
	},
	[25522] = { -- Rift Bow
		[15] = {
			power = "Flecha da Fenda",
			desc = "[Passivo] +3 Distance, +3% Chance Crítica | [Ao acertar: 22% chance] Ricochete Energia em até 2 monstro(s) a 2 SQMs por 38% do golpe (máx. 340; Recarga: 1.7s)",
			stats = { distance = 3, critChance = 3 },
			mechanics = {
				{ kind = "ricochet", id = "i25522_v15_ric", chance = 22, pctOfHit = 0.38, radius = 2, maxTargets = 2, maxDmg = 340, icdMs = 1700, dmgType = COMBAT_ENERGYDAMAGE, effect = CONST_ME_ENERGYHIT, distEffect = CONST_ANI_ENERGY }
			}
		}
	},
	[25523] = { -- Rift Crossbow
		[16] = {
			power = "Balestra Dimensional",
			desc = "[Passivo] +3 Distance, +12% Pen. Armadura, -4% Dano Recebido | [Ao acertar Gelo/Físico: 14% chance] Slow de -26% por 2.6s (Recarga: 1.8s)",
			stats = { distance = 3, armorPenPct = 12, reductionPct = 4, frostSlowChance = 14, frostSlowPct = 26 }
		}
	},
	[16111] = { -- Thorn Spitter
		[15] = {
			power = "Virote Farpado",
			desc = "[Passivo] +3 Distance | [Ao acertar Físico: 16% chance] Sangramento de 75/s por 3s (50% PvP; Recarga: 1.6s) | [Ao acertar alvo sob Sangramento] Dano extra Físico (25% do golpe + 50, máx. 410; 50% PvP; Recarga: 1.8s)",
			stats = { distance = 3, bleedChance = 16, bleedDmg = 75 },
			mechanics = {
				{ kind = "cond_exploit", id = "i16111_v15_exp", requires = "bleed", pctOfHit = 0.25, baseBonus = 50, maxDmg = 410, icdMs = 1800, dmgType = COMBAT_PHYSICALDAMAGE, effect = CONST_ME_DRAWBLOOD }
			}
		},
		[16] = {
			power = "Espinhos da Muralha",
			desc = "[Passivo] +2 Distance, +8% Dano em alvo com DoT | [Ao acertar Físico: 14% chance] Sangramento de 70/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { distance = 2, dotAmpPct = 8, bleedChance = 14, bleedDmg = 70 }
		}
	},
	[29058] = { -- Spectral Bolt
		[15] = {
			power = "Virote Espectral",
			desc = "[Passivo] +6% Dano Crítico, +10% Pen. Armadura | [Alvo >=4 SQMs] +8% Dano",
			stats = { critDamage = 6, armorPenPct = 10, sniperPct = 8 }
		}
	},
	[18304] = { -- Crystalline Arrow
		[15] = {
			power = "Estilhaço Prismático",
			desc = "[Passivo] +8% Pen. Armadura | [Ao acertar: 22% chance] Ricochete Físico em até 1 monstro(s) a 2 SQMs por 36% do golpe (máx. 330; Recarga: 1.6s)",
			stats = { armorPenPct = 8 },
			mechanics = {
				{ kind = "ricochet", id = "i18304_v15_ric", chance = 22, pctOfHit = 0.36, radius = 2, maxTargets = 1, maxDmg = 330, icdMs = 1600, dmgType = COMBAT_PHYSICALDAMAGE, effect = CONST_ME_HITAREA, distEffect = CONST_ANI_CRYSTALLINEARROW }
			}
		}
	},
	[29057] = { -- Diamond Arrow
		[15] = {
			power = "Tempestade Diamante",
			desc = "[Passivo] +5% Dano em alvo com DoT, +4% Dano extra Holy em golpe Físico puro (50% PvP)",
			stats = { dotAmpPct = 5, holyProcPct = 4 }
		},
		[16] = {
			power = "Chuva de Diamante",
			desc = "[Passivo] +8% Pen. Armadura | [Alvo <=1 SQM] +5% Dano | [Ao acertar Físico: 12% chance] Sangramento de 60/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { armorPenPct = 8, closeRangePct = 5, bleedChance = 12, bleedDmg = 60 }
		}
	},
	[8851] = { -- Royal Crossbow
		[16] = {
			power = "Virote Real",
			desc = "[Passivo] +2 Distance, +10% Pen. Armadura, +4% Dano Físico | [HP <=45%] -6% Dano Recebido",
			stats = { distance = 2, armorPenPct = 10, physicalPct = 4, lowHpDefPct = 6 }
		}
	},
	[8852] = { -- The Devileye
		[15] = {
			power = "Olho Purificado",
			desc = "[Passivo] +3% Chance Crítica, +14% Dano Crítico | [Alvo >=4 SQMs] +6% Dano | [Trade-off] +4% Dano Recebido",
			stats = { critChance = 3, critDamage = 14, sniperPct = 6, berserkTakenPct = 4 }
		},
		[16] = {
			power = "Mira Implacável",
			desc = "[Passivo] +3 Distance, +12% Pen. Armadura | [Ao acertar: 20% chance] Eco após 160ms de 36% do golpe em Físico (máx. 420; 50% PvP; Recarga: 2.4s)",
			stats = { distance = 3, armorPenPct = 12 },
			mechanics = {
				{ kind = "echo_strike", id = "i8852_v16_echo", chance = 20, pctOfHit = 0.36, maxDmg = 420, delayMs = 160, icdMs = 2400, dmgType = COMBAT_PHYSICALDAMAGE, effect = CONST_ME_HITAREA }
			}
		}
	},
	[15643] = { -- Hive Bow
		[15] = {
			power = "Enxame Áureo",
			desc = "[Passivo] +2 Distance, +5% Dano Holy | [Ao acertar: 18% chance] Ricochete Holy em até 2 monstro(s) a 2 SQMs por 36% do golpe (máx. 330; Recarga: 1.8s) | [Ao acertar] +1 carga (máx. 4, dura 6.5s, mín. 0.8s/carga); na 4ª cura aliado ferido em 4 SQMs (115 + 1.3x Distance; 70% solo) (Recarga: 5s)",
			stats = { distance = 2, holyPct = 5 },
			mechanics = {
				{ kind = "ricochet", id = "i15643_v15_ric", chance = 18, pctOfHit = 0.36, radius = 2, maxTargets = 2, maxDmg = 330, icdMs = 1800, dmgType = COMBAT_HOLYDAMAGE, effect = CONST_ME_HOLYDAMAGE },
				{ kind = "charge", id = "i15643_v15_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 5000, climaxType = "heal_pulse", baseDmg = 115, scaleStat = "distance", scaleMult = 1.3, effect = CONST_ME_HOLYAREA }
			}
		}
	},
	[6529] = { -- Infernal Bolt
		[15] = {
			power = "Fagulha Consagrada",
			desc = "[Passivo] +4% Dano Fogo, +5% Dano extra Holy em golpe Físico puro (50% PvP) | [Ao acertar Fogo/Físico: 12% chance] Queimadura de 60/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { firePct = 4, holyProcPct = 5, burnChance = 12, burnDmg = 60 }
		},
		[16] = {
			power = "Ponta Perfurante",
			desc = "[Passivo] +10% Pen. Armadura, +4% Dano em alvo <=40% HP | [Ao abater monstro] +60 HP (Recarga: 1.5s)",
			stats = { armorPenPct = 10, executePct = 4, killHealHp = 60 }
		}
	},
	[22417] = { -- Umbral Bow
		[15] = {
			power = "Arco do Ocaso",
			desc = "[Passivo] +2 Distance, +4% Dano extra Holy em golpe Físico puro (50% PvP) | [Alvo >=4 SQMs] +6% Dano",
			stats = { distance = 2, holyProcPct = 4, sniperPct = 6 }
		},
		[16] = {
			power = "Arco da Vigília",
			desc = "[Passivo] +2 Distance, -3% Dano Recebido, +7% Res. Death",
			stats = { distance = 2, reductionPct = 3, deathResPct = 7 }
		}
	},
	[22420] = { -- Umbral Crossbow
		[15] = {
			power = "Besta Umbral",
			desc = "[Passivo] +2 Distance, +3% Chance Crítica, +10% Pen. Armadura",
			stats = { distance = 2, critChance = 3, armorPenPct = 10 }
		},
		[16] = {
			power = "Besta Blindada",
			desc = "[Passivo] +2 Distance, +10% Pen. Armadura | [Melee <=1 SQM] -5% Dano Recebido",
			stats = { distance = 2, armorPenPct = 10, boxDefPct = 5 }
		}
	},
	[25885] = { -- Bow of Mayhem
		[15] = {
			power = "Arco da Discórdia",
			desc = "[Passivo] +2 Distance, +4% Chance Crítica, +10% Dano Crítico | [Trade-off] +3% Dano Recebido",
			stats = { distance = 2, critChance = 4, critDamage = 10, berserkTakenPct = 3 }
		},
		[16] = {
			power = "Tiro do Caos",
			desc = "[Passivo] +2 Distance, +3% Chance Crítica | [Alvo <=1 SQM] +6% Dano",
			stats = { distance = 2, critChance = 3, closeRangePct = 6 }
		}
	},
	[25886] = { -- Crossbow of Mayhem
		[15] = {
			power = "Besta do Caos",
			desc = "[Passivo] +2 Distance, +4% Chance Crítica, +5% Dano em alvo <=40% HP",
			stats = { distance = 2, critChance = 4, executePct = 5 }
		},
		[16] = {
			power = "Disparo Violento",
			desc = "[Passivo] +2 Distance, +12% Pen. Armadura | [HP <=50%] +7% Dano",
			stats = { distance = 2, armorPenPct = 12, lowHpOffPct = 7 }
		}
	},
	[25943] = { -- Bow of Remedy
		[15] = {
			power = "Arco Curativo",
			desc = "[Passivo] +2 Distance, +3% Life Leech, +2% Mana Leech | [Ao acertar] Pulso Vital em aliado ferido a 4 SQMs: cura 110 + 1.3x Distance (50% solo; Recarga: 4.5s)",
			stats = { distance = 2, lifeLeech = 3, manaLeech = 2 },
			mechanics = {
				{ kind = "ally_pulse", id = "i25943_v15_pls", trigger = "hit", healBase = 110, scaleStat = "distance", scaleMult = 1.3, soloFactor = 0.5, radius = 4, icdMs = 4500, effect = CONST_ME_MAGIC_GREEN }
			}
		},
		[16] = {
			power = "Arco da Sobrevivência",
			desc = "[Passivo] +2 Distance, +3% Life Leech | [Ao usar poção] +180 HP (Recarga: 8s)",
			stats = { distance = 2, lifeLeech = 3, potionExtraHp = 180 }
		}
	},
	[25947] = { -- Crossbow of Remedy
		[15] = {
			power = "Virote Drenante",
			desc = "[Passivo] +2 Distance, +3% Mana Leech | [Ao abater monstro] +120 Mana (Recarga: 1.5s)",
			stats = { distance = 2, manaLeech = 3, killHealMana = 120 }
		},
		[16] = {
			power = "Besta Restauradora",
			desc = "[Passivo] +2 Distance, +3% Life Leech, +6% Eficácia de Curas | [Ao acertar com HP <=65%: 26% chance] Restaura +2% Max HP e +2% Max Mana (Recarga: 2.2s)",
			stats = { distance = 2, lifeLeech = 3, healAmpPct = 6 },
			mechanics = {
				{ kind = "vital_leech_proc", id = "i25947_v16_vit", trigger = "hit", chance = 26, hpBelowPct = 65, healPctMaxHp = 2, manaPctMaxMana = 2, icdMs = 2200, effect = CONST_ME_MAGIC_GREEN }
			}
		}
	},
	[25983] = { -- Bow of Carving
		[15] = {
			power = "Talha Radiante",
			desc = "[Passivo] +2 Distance, +5% Dano Holy | [Alvo >=4 SQMs] +7% Dano",
			stats = { distance = 2, holyPct = 5, sniperPct = 7 }
		},
		[16] = {
			power = "Arco Talhado",
			desc = "[Passivo] +2 Distance, +2 Shielding | [Alvo <=1 SQM] +6% Dano",
			stats = { distance = 2, shielding = 2, closeRangePct = 6 }
		}
	},
	[25987] = { -- Crossbow of Carving
		[15] = {
			power = "Virote Entalhado",
			desc = "[Passivo] +2 Distance, +8% Dano Crítico, +11% Pen. Armadura",
			stats = { distance = 2, critDamage = 8, armorPenPct = 11 }
		},
		[16] = {
			power = "Besta Entalhada",
			desc = "[Passivo] +2 Distance, +5% Dano em alvo <=40% HP | [Melee <=1 SQM] -5% Dano Recebido",
			stats = { distance = 2, executePct = 5, boxDefPct = 5 }
		}
	},
	[18454] = { -- Mycological Bow
		[15] = {
			power = "Flecha Esporífera",
			desc = "[Passivo] +2 Distance, +6% Dano em alvo com DoT | [Ao acertar Terra/Físico: 15% chance] Veneno de 65/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { distance = 2, dotAmpPct = 6, poisonChance = 15, poisonDmg = 65 }
		},
		[16] = {
			power = "Arco Fúngico",
			desc = "[Passivo] +2 Distance, +7% Res. Terra | [Ao acertar Terra/Físico: 14% chance] Veneno de 60/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { distance = 2, earthResPct = 7, poisonChance = 14, poisonDmg = 60 }
		}
	},
	[18453] = { -- Crystal Crossbow
		[15] = {
			power = "Disparo Cristalino",
			desc = "[Passivo] +2 Distance, +3% Chance Crítica, +3% Esquiva (Recarga global 1.2s)",
			stats = { distance = 2, critChance = 3, dodgePct = 3 }
		},
		[16] = {
			power = "Balestra de Cristal",
			desc = "[Passivo] +2 Distance, +2 Shielding, +7% Res. Gelo | [Ao atacar com HP <=75%] Barreira de 6% Max HP (teto 15% HP/750, dura 4.5s; Recarga: 8s)",
			stats = { distance = 2, shielding = 2, iceResPct = 7 },
			mechanics = {
				{ kind = "barrier", id = "i18453_v16_bar", trigger = "on_attack", durationMs = 4500, hpBelowPct = 75, pctMaxHp = 6, icdMs = 8000, effect = CONST_ME_MAGIC_BLUE }
			}
		}
	},
	[21690] = { -- Triple Bolt Crossbow
		[15] = {
			power = "Saraivada Tripla",
			desc = "[Passivo] +2 Distance | [Ao acertar] +1 carga (máx. 3, dura 6.5s, mín. 0.8s/carga); na 3ª causa 115 + 1.5x Distance Físico no alvo (50% PvP) (Recarga: 4.2s)",
			stats = { distance = 2 },
			mechanics = {
				{ kind = "charge", id = "i21690_v15_chg", trigger = "hit", maxStacks = 3, stackIcdMs = 850, durationMs = 6500, climaxIcdMs = 4200, climaxType = "burst", baseDmg = 115, scaleStat = "distance", scaleMult = 1.5, dmgType = COMBAT_PHYSICALDAMAGE, effect = CONST_ME_HITAREA }
			}
		},
		[16] = {
			power = "Disparo em Trinca",
			desc = "[Passivo] +2 Distance | [Alvo <=1 SQM] +7% Dano | [Ao acertar] +1 carga (máx. 3, dura 6.5s, mín. 0.8s/carga); na 3ª gera Barreira de 7% Max HP (máx. 750, dura 4.5s) (Recarga: 5.5s)",
			stats = { distance = 2, closeRangePct = 7 },
			mechanics = {
				{ kind = "charge", id = "i21690_v16_chg", trigger = "hit", maxStacks = 3, stackIcdMs = 850, durationMs = 6500, climaxIcdMs = 5500, climaxType = "barrier", barrierPct = 7, effect = CONST_ME_BLOCKHIT }
			}
		}
	},
	[8855] = { -- Composite Hornbow
		[15] = {
			power = "Arco Composto",
			desc = "[Passivo] +2 Distance, +12 Velocidade | [Alvo >=4 SQMs] +7% Dano",
			stats = { distance = 2, speed = 12, sniperPct = 7 }
		},
		[16] = {
			power = "Arco de Chifre",
			desc = "[Passivo] +2 Distance, +160 Max HP | [Alvo <=1 SQM] +5% Dano",
			stats = { distance = 2, maxHp = 160, closeRangePct = 5 }
		}
	},
	[8856] = { -- Yol's Bow
		[15] = {
			power = "Flecha de Yol",
			desc = "[Passivo] +2 Distance, +3% Chance Crítica | [Alvo >=4 SQMs] +8% Dano",
			stats = { distance = 2, critChance = 3, sniperPct = 8 }
		},
		[16] = {
			power = "Alcance de Yol",
			desc = "[Passivo] +2 Distance, +3% Esquiva (Recarga global 1.2s) | [Alvo >=4 SQMs] +6% Dano",
			stats = { distance = 2, dodgePct = 3, sniperPct = 6 }
		}
	},
	[8857] = { -- Silkweaver Bow
		[15] = {
			power = "Teia Veloz",
			desc = "[Passivo] +2 Distance, +18 Velocidade, +3% Esquiva (Recarga global 1.2s)",
			stats = { distance = 2, speed = 18, dodgePct = 3 }
		},
		[16] = {
			power = "Arco de Seda",
			desc = "[Passivo] +2 Distance, +4% Esquiva (Recarga global 1.2s) | [Ao esquivar] +22 Velocidade (2.5s), +2% Max Mana (Recarga: 2s)",
			stats = { distance = 2, dodgePct = 4 },
			mechanics = {
				{ kind = "dodge_react", id = "i8857_v16_ddg", manaGainPct = 2, hasteSpeed = 22, hasteMs = 2500, icdMs = 2000 }
			}
		}
	},
	[8858] = { -- Elethriel's Elemental Bow
		[15] = {
			power = "Fúria de Elethriel",
			desc = "[Passivo] +2 Distance, +5% Dano Energia | [Ao acertar Energia/Físico: 12% chance] Raio em até 2 monstros (2 SQMs) por 70 Energia (Recarga: 1.6s)",
			stats = { distance = 2, energyPct = 5, chainShockChance = 12, chainShockDmg = 70 }
		},
		[16] = {
			power = "Bastião Elemental",
			desc = "[Passivo] +2 Distance, +5% Res. Fogo, +5% Res. Gelo, +5% Res. Energia",
			stats = { distance = 2, fireResPct = 5, iceResPct = 5, energyResPct = 5 }
		}
	},
	[13873] = { -- Shimmer Bow
		[15] = {
			power = "Arco Cintilante",
			desc = "[Passivo] +2 Distance, +4% Dano extra Holy em golpe Físico puro (50% PvP), +3% Esquiva (Recarga global 1.2s)",
			stats = { distance = 2, holyProcPct = 4, dodgePct = 3 }
		},
		[16] = {
			power = "Reflexo Cintilante",
			desc = "[Passivo] +2 Distance, +4% Esquiva (Recarga global 1.2s) | [Ao esquivar] contra-ataque Holy (80 + 1.2x Distance <=6 SQMs; 50% PvP) (Recarga: 2s)",
			stats = { distance = 2, dodgePct = 4 },
			mechanics = {
				{ kind = "dodge_react", id = "i13873_v16_ddg", counterDmg = 80, scaleStat = "distance", scaleMult = 1.2, icdMs = 2000, dmgType = COMBAT_HOLYDAMAGE, effect = CONST_ME_HOLYDAMAGE, distEffect = CONST_ANI_HOLY }
			}
		}
	},
	[15644] = { -- Ornate Crossbow
		[15] = {
			power = "Besta Ornamentada",
			desc = "[Passivo] +2 Distance, +9% Pen. Armadura, +4% Dano Holy",
			stats = { distance = 2, armorPenPct = 9, holyPct = 4 }
		},
		[16] = {
			power = "Balestra Dourada",
			desc = "[Passivo] +2 Distance, +12% Cura/Mana de Poções | [Ao usar poção] Barreira de 5% Max HP fora de PZ (máx. 750, dura 4.5s) (Recarga: 8s)",
			stats = { distance = 2, potionAmpPct = 12, potionBarrierPct = 5 }
		}
	},
	[8853] = { -- The Ironworker
		[15] = {
			power = "Ferro Pesado",
			desc = "[Passivo] +2 Distance, +11% Pen. Armadura, +4% Dano em alvo <=40% HP",
			stats = { distance = 2, armorPenPct = 11, executePct = 4 }
		},
		[16] = {
			power = "Bastião do Ferreiro",
			desc = "[Passivo] +2 Distance, +6% Res. Física | [Melee <=1 SQM] -5% Dano Recebido",
			stats = { distance = 2, boxDefPct = 5, physResPct = 6 }
		}
	},
	[8850] = { -- Chain Bolter
		[15] = {
			power = "Disparo em Cadeia",
			desc = "[Passivo] +2 Distance | [Alvo <=1 SQM] +5% Dano | [Ao acertar Energia/Físico: 12% chance] Raio em até 2 monstros (2 SQMs) por 70 Energia (Recarga: 1.6s)",
			stats = { distance = 2, closeRangePct = 5, chainShockChance = 12, chainShockDmg = 70 }
		},
		[16] = {
			power = "Rajada de Curto Alcance",
			desc = "[Passivo] +2 Distance | [Melee <=1 SQM] -4% Dano Recebido | [Alvo <=1 SQM] +7% Dano",
			stats = { distance = 2, boxDefPct = 4, closeRangePct = 7 }
		}
	},
	[5803] = { -- Arbalest
		[15] = {
			power = "Arbaleste Real",
			desc = "[Passivo] +2 Distance, +7% Dano Crítico | [Alvo >=4 SQMs] +7% Dano",
			stats = { distance = 2, critDamage = 7, sniperPct = 7 }
		},
		[16] = {
			power = "Arbaleste Tática",
			desc = "[Passivo] +2 Distance, +9% Pen. Armadura, -3% Dano Recebido",
			stats = { distance = 2, armorPenPct = 9, reductionPct = 3 }
		}
	},
	[29059] = { -- Royal Star
		[15] = {
			power = "Estrela Solar",
			desc = "[Passivo] +3% Chance Crítica, +5% Dano Fogo | [Ao acertar Fogo/Físico: 14% chance] Queimadura de 65/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { critChance = 3, firePct = 5, burnChance = 14, burnDmg = 65 }
		},
		[16] = {
			power = "Estrela da Guarda",
			desc = "[Passivo] +2 Shielding | [Melee <=1 SQM] -5% Dano Recebido | [Ao acertar Fogo/Físico: 12% chance] Queimadura de 60/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { shielding = 2, boxDefPct = 5, burnChance = 12, burnDmg = 60 }
		}
	},
	[7368] = { -- Assassin Star
		[15] = {
			power = "Estrela Letal",
			desc = "[Passivo] +4% Chance Crítica, +8% Dano Crítico, +5% Dano em alvo <=40% HP",
			stats = { critChance = 4, critDamage = 8, executePct = 5 }
		},
		[16] = {
			power = "Estrela da Emboscada",
			desc = "[Passivo] +3% Esquiva (Recarga global 1.2s) | [Alvo <=1 SQM] +7% Dano | [Ao acertar Físico: 12% chance] Sangramento de 65/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { dodgePct = 3, closeRangePct = 7, bleedChance = 12, bleedDmg = 65 }
		}
	},
	[29036] = { -- Leaf Star
		[15] = {
			power = "Folha Cortante",
			desc = "[Passivo] +14 Velocidade, +5% Dano Terra | [Ao acertar Terra/Físico: 14% chance] Veneno de 60/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { speed = 14, earthPct = 5, poisonChance = 14, poisonDmg = 60 }
		},
		[16] = {
			power = "Estrela Silvestre",
			desc = "[Passivo] +2 Shielding, +6% Eficácia de Curas, +6% Res. Terra",
			stats = { shielding = 2, healAmpPct = 6, earthResPct = 6 }
		}
	},
	[23529] = { -- Glooth Spear
		[15] = {
			power = "Lança Alquímica",
			desc = "[Passivo] +10% Cura/Mana de Poções | [Ao acertar Terra/Físico: 14% chance] Veneno de 60/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { potionAmpPct = 10, poisonChance = 14, poisonDmg = 60 }
		},
		[16] = {
			power = "Lança de Glooth",
			desc = "[Passivo] +2 Shielding | [Alvo <=1 SQM] +6% Dano | [Ao usar poção] +180 HP (Recarga: 8s)",
			stats = { shielding = 2, closeRangePct = 6, potionExtraHp = 180 }
		}
	},
	[7367] = { -- Enchanted Spear
		[15] = {
			power = "Lança Consagrada",
			desc = "[Passivo] +12 Mana/s, +5% Dano Holy, +4% Dano extra Holy em golpe Físico puro (50% PvP)",
			stats = { manaRegen = 12, holyPct = 5, holyProcPct = 4 }
		},
		[16] = {
			power = "Lança Sentinelar",
			desc = "[Passivo] +2 Shielding, -3% Dano Recebido | [HP <=45%] -6% Dano Recebido",
			stats = { shielding = 2, reductionPct = 3, lowHpDefPct = 6 }
		}
	},
	[18435] = { -- Prismatic Bolt
		[15] = {
			power = "Virote Prismático",
			desc = "[Passivo] +3% Chance Crítica, +10% Pen. Armadura",
			stats = { critChance = 3, armorPenPct = 10 }
		},
		[16] = {
			power = "Virote Refratário",
			desc = "[Passivo] +10% Pen. Armadura, +3% Esquiva (Recarga global 1.2s)",
			stats = { armorPenPct = 10, dodgePct = 3 }
		}
	},
	[18436] = { -- Drill Bolt
		[15] = {
			power = "Virote Perfurante",
			desc = "[Passivo] +12% Pen. Armadura, +4% Dano em alvo <=40% HP",
			stats = { armorPenPct = 12, executePct = 4 }
		},
		[16] = {
			power = "Broca de Aço",
			desc = "[Passivo] +13% Pen. Armadura | [Alvo <=1 SQM] +6% Dano",
			stats = { armorPenPct = 13, closeRangePct = 6 }
		}
	},
	[18437] = { -- Envenomed Arrow
		[15] = {
			power = "Flecha Peçonhenta",
			desc = "[Passivo] +8% Dano em alvo com DoT | [Ao acertar Terra/Físico: 18% chance] Veneno de 70/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { dotAmpPct = 8, poisonChance = 18, poisonDmg = 70 }
		},
		[16] = {
			power = "Ponta Tóxica",
			desc = "[Ao acertar Terra/Físico: 16% chance] Veneno de 65/s por 3s (50% PvP; Recarga: 1.6s) | [Ao acertar alvo sob Veneno] Dano extra Terra (24% do golpe + 45, máx. 380; 50% PvP; Recarga: 1.8s)",
			stats = { poisonChance = 16, poisonDmg = 65 },
			mechanics = {
				{ kind = "cond_exploit", id = "i18437_v16_exp", requires = "poison", pctOfHit = 0.24, baseBonus = 45, maxDmg = 380, icdMs = 1800, dmgType = COMBAT_EARTHDAMAGE, effect = CONST_ME_GREEN_RINGS }
			}
		}
	},
	[7365] = { -- Onyx Arrow
		[15] = {
			power = "Flecha de Ônix",
			desc = "[Passivo] +3% Chance Crítica, +4% Dano Death | [Alvo >=4 SQMs] +6% Dano",
			stats = { critChance = 3, deathPct = 4, sniperPct = 6 }
		}
	},
	[7364] = { -- Sniper Arrow
		[16] = {
			power = "Flecha de Precisão",
			desc = "[Passivo] +9% Pen. Armadura | [Alvo >=4 SQMs] +8% Dano",
			stats = { armorPenPct = 9, sniperPct = 8 }
		}
	},
	[7838] = { -- Flash Arrow
		[16] = {
			power = "Flecha Voltaica",
			desc = "[Passivo] +5% Dano Energia | [Ao acertar Energia/Físico: 14% chance] Raio em até 2 monstros (2 SQMs) por 70 Energia (Recarga: 1.6s)",
			stats = { energyPct = 5, chainShockChance = 14, chainShockDmg = 70 }
		}
	},
	[7839] = { -- Shiver Arrow
		[16] = {
			power = "Flecha Glacial",
			desc = "[Passivo] +5% Dano Gelo, +7% Dano em alvo com Slow | [Ao acertar Gelo/Físico: 16% chance] Slow de -28% por 2.6s (Recarga: 1.8s)",
			stats = { icePct = 5, ccAmpPct = 7, frostSlowChance = 16, frostSlowPct = 28 }
		}
	},
	[7840] = { -- Flaming Arrow
		[15] = {
			power = "Flecha Incendiária",
			desc = "[Passivo] +5% Dano Fogo, +7% Dano em alvo com DoT | [Ao acertar Fogo/Físico: 16% chance] Queimadura de 65/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { firePct = 5, dotAmpPct = 7, burnChance = 16, burnDmg = 65 }
		}
	},
	[7850] = { -- Earth Arrow
		[15] = {
			power = "Flecha Terrestre",
			desc = "[Passivo] +5% Dano Terra | [Ao acertar Terra/Físico: 15% chance] Veneno de 65/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { earthPct = 5, poisonChance = 15, poisonDmg = 65 }
		}
	},
	[15648] = { -- Tarsal Arrow
		[15] = {
			power = "Flecha Tarsal",
			desc = "[Passivo] +3% Chance Crítica, +9% Pen. Armadura | [Alvo >=4 SQMs] +6% Dano",
			stats = { critChance = 3, armorPenPct = 9, sniperPct = 6 }
		}
	},
	[15649] = { -- Vortex Bolt
		[15] = {
			power = "Virote Vórtice",
			desc = "[Passivo] +15 Velocidade, +4% Dano Energia | [Ao acertar Energia/Físico: 12% chance] Raio em até 2 monstros (2 SQMs) por 70 Energia (Recarga: 1.6s)",
			stats = { speed = 15, energyPct = 4, chainShockChance = 12, chainShockDmg = 70 }
		}
	},
	[7363] = { -- Piercing Bolt
		[15] = {
			power = "Virote Perfurador",
			desc = "[Passivo] +11% Pen. Armadura, +4% Dano em alvo <=40% HP",
			stats = { armorPenPct = 11, executePct = 4 }
		}
	},
	[2547] = { -- Power Bolt
		[15] = {
			power = "Virote Poderoso",
			desc = "[Passivo] +7% Dano Crítico, +5% Dano Físico",
			stats = { critDamage = 7, physicalPct = 5 }
		}
	},
	[2546] = { -- Burst Arrow
		[15] = {
			power = "Flecha Explosiva",
			desc = "[Passivo] +5% Dano Fogo | [Ao acertar] +1 carga (máx. 4, dura 6.5s, mín. 0.8s/carga); na 4ª explode Fogo 3x3 (110 + 1.3x Distance no alvo; 75% em até 3 monstros adjacentes; 50% PvP) (Recarga: 4.8s)",
			stats = { firePct = 5 },
			mechanics = {
				{ kind = "charge", id = "i2546_v15_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 4800, climaxType = "area_burst", baseDmg = 110, scaleStat = "distance", scaleMult = 1.3, dmgType = COMBAT_FIREDAMAGE, effect = CONST_ME_FIREAREA }
			}
		}
	},
	[7438] = { -- Elvish Bow
		[15] = {
			power = "Arco Élfico",
			desc = "[Passivo] +2 Distance, +4% Esquiva (Recarga global 1.2s) | [Alvo >=4 SQMs] +7% Dano",
			stats = { distance = 2, dodgePct = 4, sniperPct = 7 }
		}
	},
	[21696] = { -- Icicle Bow
		[15] = {
			power = "Arco de Gelo",
			desc = "[Passivo] +2 Distance, +5% Dano Gelo | [Ao acertar Gelo/Físico: 14% chance] Slow de -28% por 2.6s (Recarga: 1.8s)",
			stats = { distance = 2, icePct = 5, frostSlowChance = 14, frostSlowPct = 28 }
		}
	},
	-- === ESCUDOS & SPELLBOOKS ===
	[22424] = { -- Umbral Master Spellbook
		[11] = {
			power = "Grimório da Pira",
			desc = "[Passivo] +2 ML | [Sob Utamo Vita] -8% Dano Recebido | [Ao atacar] Restaura +55 Mana (Recarga: 2.2s)",
			stats = { ml = 2, manaShieldEffPct = 8 },
			mechanics = {
				{ kind = "mana_refund", id = "i22424_v11_mrf", trigger = "attack", refundMana = 55, icdMs = 2200, effect = CONST_ME_MAGIC_BLUE }
			}
		},
		[12] = {
			power = "Códice Umbral",
			desc = "[Passivo] +2 ML, +5% Dano Death | [Sob Utamo Vita] -8% Dano Recebido",
			stats = { ml = 2, deathPct = 5, manaShieldEffPct = 8 }
		},
		[13] = {
			power = "Códice da Vida",
			desc = "[Passivo] +2 ML, +7% Eficácia de Curas | [Ao curar] Barreira de 7% Max HP (teto 15% HP/750, dura 4.5s; Recarga: 8s)",
			stats = { ml = 2, healAmpPct = 7 },
			mechanics = {
				{ kind = "barrier", id = "i22424_v13_bar", trigger = "on_heal", durationMs = 4500, pctMaxHp = 7, icdMs = 8000, effect = CONST_ME_MAGIC_GREEN }
			}
		},
		[14] = {
			power = "Códice do Inverno",
			desc = "[Passivo] +2 ML, +5% Dano Gelo | [Ao acertar Gelo/Físico: 14% chance] Slow de -28% por 2.6s (Recarga: 1.8s)",
			stats = { ml = 2, icePct = 5, frostSlowChance = 14, frostSlowPct = 28 }
		}
	},
	[8918] = { -- Spellbook of Dark Mysteries
		[12] = {
			power = "Páginas Proibidas",
			desc = "[Passivo] +2 ML | [Sob Utamo Vita] -10% Dano Recebido | [Ao sofrer golpe sob Utamo Vita] +45 Mana (Recarga: 2.5s)",
			stats = { ml = 2, manaShieldEffPct = 10 },
			mechanics = {
				{ kind = "mana_shield_absorb", id = "i8918_v12_msa", manaRestore = 45, icdMs = 2500, effect = CONST_ME_MORTAREA }
			}
		}
	},
	[12647] = { -- Snake God's Wristguard
		[13] = {
			power = "Bracelete Ofídico",
			desc = "[Passivo] +1 ML, +9% Dano em alvo com DoT | [Ao acertar Terra/Físico: 16% chance] Veneno de 65/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { ml = 1, dotAmpPct = 9, poisonChance = 16, poisonDmg = 65 }
		},
		[14] = {
			power = "Escama Criogênica",
			desc = "[Passivo] +1 ML | [Sob Utamo Vita] -8% Dano Recebido | [Ao sofrer golpe sob Utamo Vita] Barreira de 6% Max HP (máx. 750, dura 4s) (Recarga: 3s)",
			stats = { ml = 1, manaShieldEffPct = 8 },
			mechanics = {
				{ kind = "mana_shield_absorb", id = "i12647_v14_msa", convertBarrierPct = 6, icdMs = 3000, effect = CONST_ME_ICEATTACK }
			}
		}
	},
	[16112] = { -- Spellbook of Ancient Arcana
		[11] = {
			power = "Tomo Primordial",
			desc = "[Passivo] +2 ML, +6% Dano Fogo | [Mana >=70%] +8% Dano",
			stats = { ml = 2, firePct = 6, highManaDmgPct = 8 }
		},
		[12] = {
			power = "Cifra do Abismo",
			desc = "[Passivo] +2 ML | [Sob Utamo Vita] -8% Dano Recebido | [Ao sofrer golpe sob Utamo Vita] +3% Max HP (Recarga: 2.8s)",
			stats = { ml = 2, manaShieldEffPct = 8 },
			mechanics = {
				{ kind = "mana_shield_absorb", id = "i16112_v12_msa", healHpPct = 3, icdMs = 2800, effect = CONST_ME_MAGIC_BLUE }
			}
		},
		[13] = {
			power = "Grimório da Floresta",
			desc = "[Passivo] +2 ML, +7% Eficácia de Curas, +6% Res. Terra",
			stats = { ml = 2, healAmpPct = 7, earthResPct = 6 }
		}
	},
	[18401] = { -- Spellbook of Vigilance
		[13] = {
			power = "Vigília da Clareira",
			desc = "[Passivo] +1 ML, -4% Dano Recebido | [Ao curar] +1 carga (máx. 3, dura 7s, mín. 0.9s/carga); na 3ª gera Barreira de 9% Max HP (máx. 750, dura 4.5s) (Recarga: 6s)",
			stats = { ml = 1, reductionPct = 4 },
			mechanics = {
				{ kind = "charge", id = "i18401_v13_chg", trigger = "heal", maxStacks = 3, stackIcdMs = 900, durationMs = 7000, climaxIcdMs = 6000, climaxType = "barrier", barrierPct = 9, effect = CONST_ME_MAGIC_GREEN }
			}
		},
		[14] = {
			power = "Vigília Glacial",
			desc = "[Passivo] +1 ML | [HP <=45%] -8% Dano Recebido | [Ao sofrer golpe >=4% Max HP] Barreira de 8% Max HP (teto 15% HP/750, dura 4.5s; Recarga: 8s)",
			stats = { ml = 1, lowHpDefPct = 8 },
			mechanics = {
				{ kind = "barrier", id = "i18401_v14_bar", trigger = "on_hurt", durationMs = 4500, minHitPct = 4, pctMaxHp = 8, icdMs = 8000, effect = CONST_ME_ICETORNADO }
			}
		}
	},
	[29004] = { -- Wooden Spellbook
		[13] = {
			power = "Grimório de Cerne",
			desc = "[Passivo] +2 ML, +8% Eficácia de Curas | [Melee <=1 SQM] -4% Dano Recebido | [Ao acertar] Pulso Vital em aliado ferido a 4 SQMs: cura 110 + 1.3x ML (50% solo; Recarga: 4.5s)",
			stats = { ml = 2, healAmpPct = 8, boxDefPct = 4 },
			mechanics = {
				{ kind = "ally_pulse", id = "i29004_v13_pls", trigger = "hit", healBase = 110, scaleStat = "ml", scaleMult = 1.3, soloFactor = 0.5, radius = 4, icdMs = 4500, effect = CONST_ME_MAGIC_GREEN }
			}
		}
	},
	[15413] = { -- Ornate Shield
		[17] = {
			power = "Muralha Carmesim",
			desc = "[Passivo] +3 Shielding, -4% Dano Recebido | [HP <=50%] +6% Dano | [Ao sofrer golpe >=4% Max HP] Barreira de 8% Max HP (teto 15% HP/750, dura 4.5s; Recarga: 8s)",
			stats = { shielding = 3, reductionPct = 4, lowHpOffPct = 6 },
			mechanics = {
				{ kind = "barrier", id = "i15413_v17_bar", trigger = "on_hurt", durationMs = 4500, minHitPct = 4, pctMaxHp = 8, icdMs = 8000, effect = CONST_ME_DRAWBLOOD }
			}
		},
		[18] = {
			power = "Égide da Vanguarda",
			desc = "[Passivo] +3 Shielding | [Melee <=1 SQM] -5% Dano Recebido | [Ao sofrer golpe] +1 carga (máx. 4, dura 6.5s, mín. 0.8s/carga); na 4ª gera Barreira de 9% Max HP (máx. 750, dura 4.5s) (Recarga: 6s)",
			stats = { shielding = 3, boxDefPct = 5 },
			mechanics = {
				{ kind = "charge", id = "i15413_v18_chg", trigger = "hurt", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 6000, climaxType = "barrier", barrierPct = 9, effect = CONST_ME_HOLYDAMAGE }
			}
		}
	},
	[12644] = { -- Shield of Corruption
		[17] = {
			power = "Baluarte Sanguinário",
			desc = "[Passivo] +2 Sword, +2 Shielding, +7% Dano em alvo com DoT | [Ao acertar Físico: 14% chance] Sangramento de 75/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { sword = 2, shielding = 2, dotAmpPct = 7, bleedChance = 14, bleedDmg = 75 }
		}
	},
	[2514] = { -- Mastermind Shield
		[18] = {
			power = "Bastião Estrategista",
			desc = "[Passivo] +4 Shielding, 5% Reflexão Holy em Melee <=2 SQMs (teto 15% HP; 50% PvP) | [Ao sofrer golpe Físico <=2 SQMs] Contra-golpe Holy (55 + 2.2x Shielding; 50% PvP; Recarga: 2s)",
			stats = { shielding = 4, reflectPct = 5 },
			mechanics = {
				{ kind = "shield_counter", id = "i2514_v18_cnt", baseDmg = 55, scaleStat = "shielding", scaleMult = 2.2, icdMs = 2000, dmgType = COMBAT_HOLYDAMAGE, effect = CONST_ME_HOLYDAMAGE }
			}
		}
	},
	[32421] = { -- Falcon Shield
		[16] = {
			power = "Broquel Sentinela",
			desc = "[Passivo] +3 Shielding, +4% Dano Holy | [Ao sofrer golpe Físico <=2 SQMs] Contra-golpe Holy (65 + 1.6x Shielding; cura +95 HP; 50% PvP; Recarga: 2.2s)",
			stats = { shielding = 3, holyPct = 4 },
			mechanics = {
				{ kind = "shield_counter", id = "i32421_v16_cnt", baseDmg = 65, scaleStat = "shielding", scaleMult = 1.6, healSelf = 95, icdMs = 2200, dmgType = COMBAT_HOLYDAMAGE, effect = CONST_ME_HOLYAREA }
			}
		},
		[18] = {
			power = "Asa do Guardião",
			desc = "[Passivo] +3 Shielding | [HP <=45%] -8% Dano Recebido | [Ao sofrer golpe] +1 carga (máx. 4, dura 6.5s, mín. 0.8s/carga); na 4ª explode Holy 3x3 (130 + 2.2x Shielding no alvo; 75% em até 3 monstros adjacentes; 50% PvP) (Recarga: 5.5s)",
			stats = { shielding = 3, lowHpDefPct = 8 },
			mechanics = {
				{ kind = "charge", id = "i32421_v18_chg", trigger = "hurt", maxStacks = 4, stackIcdMs = 750, durationMs = 6500, climaxIcdMs = 5500, climaxType = "area_burst", baseDmg = 130, scaleStat = "shielding", scaleMult = 2.2, dmgType = COMBAT_HOLYDAMAGE, effect = CONST_ME_HOLYAREA }
			}
		}
	},
	[32422] = { -- Falcon Escutcheon
		[18] = {
			power = "Brasão Soberano",
			desc = "[Passivo] +4 Shielding, -5% Dano Recebido, 5% Reflexão Holy em Melee <=2 SQMs (teto 15% HP; 50% PvP) | [Ao sofrer golpe Físico <=2 SQMs] Contra-golpe Holy (65 + 2.2x Shielding; aplica -25% Slow (2.2s); 50% PvP; Recarga: 2.4s)",
			stats = { shielding = 4, reductionPct = 5, reflectPct = 5 },
			mechanics = {
				{ kind = "shield_counter", id = "i32422_v18_cnt", baseDmg = 65, scaleStat = "shielding", scaleMult = 2.2, applySlow = true, icdMs = 2400, dmgType = COMBAT_HOLYDAMAGE, effect = CONST_ME_HOLYDAMAGE }
			}
		}
	},
	[30885] = { -- Gnome Shield
		[16] = {
			power = "Condutor de Cristal",
			desc = "[Passivo] +3 Shielding, +4% Esquiva (Recarga global 1.2s) | [Ao esquivar] contra-ataque Energia (85 + 2x Shielding <=6 SQMs; 50% PvP) (Recarga: 2s)",
			stats = { shielding = 3, dodgePct = 4 },
			mechanics = {
				{ kind = "dodge_react", id = "i30885_v16_ddg", counterDmg = 85, scaleStat = "shielding", scaleMult = 2, icdMs = 2000, dmgType = COMBAT_ENERGYDAMAGE, effect = CONST_ME_ENERGYHIT, distEffect = CONST_ANI_ENERGY }
			}
		},
		[18] = {
			power = "Escudo Tesla",
			desc = "[Passivo] +3 Shielding | [Melee <=1 SQM] -5% Dano Recebido | [Ao sofrer golpe Físico <=2 SQMs] Contra-golpe Energia (60 + 2.1x Shielding; 50% PvP; Recarga: 2s)",
			stats = { shielding = 3, boxDefPct = 5 },
			mechanics = {
				{ kind = "shield_counter", id = "i30885_v18_cnt", baseDmg = 60, scaleStat = "shielding", scaleMult = 2.1, icdMs = 2000, dmgType = COMBAT_ENERGYDAMAGE, effect = CONST_ME_ENERGYHIT }
			}
		}
	},
	[25382] = { -- Rift Shield
		[17] = {
			power = "Aparo da Fenda",
			desc = "[Passivo] +3 Shielding, +4% Chance Crítica | [HP <=50%] +8% Dano | [Trade-off] +4% Dano Recebido",
			stats = { shielding = 3, critChance = 4, lowHpOffPct = 8, berserkTakenPct = 4 }
		},
		[18] = {
			power = "Égide Planar",
			desc = "[Passivo] +4 Shielding, +10% Res. Death | [Ao sofrer golpe >=4% Max HP] Barreira de 7% Max HP (teto 15% HP/750, dura 4.5s; Recarga: 8s)",
			stats = { shielding = 4, deathResPct = 10 },
			mechanics = {
				{ kind = "barrier", id = "i25382_v18_bar", trigger = "on_hurt", durationMs = 4500, minHitPct = 4, pctMaxHp = 7, icdMs = 8000, effect = CONST_ME_MORTAREA }
			}
		}
	},
	[2522] = { -- Great Shield
		[18] = {
			power = "Colosso Ancestral",
			desc = "[Passivo] +4 Shielding, +260 Max HP, +6% Dano Holy, 4% Reflexão Holy em Melee <=2 SQMs (teto 15% HP; 50% PvP)",
			stats = { shielding = 4, maxHp = 260, holyPct = 6, reflectPct = 4 }
		}
	},
	[2523] = { -- Blessed Shield
		[15] = {
			power = "Aura Seráfica",
			desc = "[Passivo] +2 Distance, +2 Shielding, +4% Dano extra Holy em golpe Físico puro (50% PvP) | [Ao acertar] Pulso Vital em aliado ferido a 4 SQMs: cura 100 + 1.2x Distance (50% solo; Recarga: 4.5s)",
			stats = { distance = 2, shielding = 2, holyProcPct = 4 },
			mechanics = {
				{ kind = "ally_pulse", id = "i2523_v15_pls", trigger = "hit", healBase = 100, scaleStat = "distance", scaleMult = 1.2, soloFactor = 0.5, radius = 4, icdMs = 4500, effect = CONST_ME_HOLYAREA }
			}
		},
		[18] = {
			power = "Milagre Consagrado",
			desc = "[Passivo] +5 Shielding, +8% Eficácia de Curas | [Ao sofrer golpe >=12% Max HP deixando HP <=28%] -35% Dano do golpe, limpa Sangramento/Slow e Barreira de 12% Max HP (máx. 750, dura 4.5s; Recarga: 50s)",
			stats = { shielding = 5, healAmpPct = 8 },
			mechanics = {
				{ kind = "last_stand", id = "i2523_v18_ls", thresholdPct = 28, hitMitigatePct = 35, cleanse = true, barrierPct = 12, icdMs = 50000, effect = CONST_ME_HOLYAREA }
			}
		}
	},
	[2520] = { -- Demon Shield
		[11] = {
			power = "Égide Infernal",
			desc = "[Passivo] +2 ML, -3% Dano Recebido, +7% Res. Fogo | [Ao sofrer golpe Físico <=2 SQMs] Contra-golpe Fogo (55 + 1.6x ML; 50% PvP; Recarga: 2.2s)",
			stats = { ml = 2, reductionPct = 3, fireResPct = 7 },
			mechanics = {
				{ kind = "shield_counter", id = "i2520_v11_cnt", baseDmg = 55, scaleStat = "ml", scaleMult = 1.6, icdMs = 2200, dmgType = COMBAT_FIREDAMAGE, effect = CONST_ME_HITBYFIRE }
			}
		},
		[18] = {
			power = "Bastião Demoníaco",
			desc = "[Passivo] +2 Shielding, -4% Dano Recebido, +5% Res. Fogo | [Melee <=1 SQM] -5% Dano Recebido",
			stats = { shielding = 2, reductionPct = 4, boxDefPct = 5, fireResPct = 5 }
		}
	},
	[8902] = { -- Spellbook of Mind Control
		[12] = {
			power = "Domínio Psíquico",
			desc = "[Passivo] +2 ML, 2% do dano Death/Energia em Mana (50% PvP) | [Sob Utamo Vita] -5% Dano Recebido | [Ao atacar com Mana <=60%] Restaura +40 Mana (Recarga: 2.4s)",
			stats = { ml = 2, siphonManaPct = 2, manaShieldEffPct = 5 },
			mechanics = {
				{ kind = "mana_refund", id = "i8902_v12_mrf", trigger = "attack", maxManaBelowPct = 60, refundMana = 40, icdMs = 2400, effect = CONST_ME_MAGIC_BLUE }
			}
		},
		[13] = {
			power = "Tomo da Simbiose",
			desc = "[Passivo] +2 ML, +6% Eficácia de Curas, +8% Dano em alvo com DoT, +5% Dano em alvo com Slow",
			stats = { ml = 2, healAmpPct = 6, dotAmpPct = 8, ccAmpPct = 5 }
		}
	},
	[18410] = { -- Prismatic Shield
		[17] = {
			power = "Refração Cortante",
			desc = "[Passivo] +2 Shielding, +3% Chance Crítica, +3% Esquiva (Recarga global 1.2s) | [Ao esquivar] Barreira de 6% Max HP (teto 15% HP/750, dura 4s; Recarga: 7s)",
			stats = { shielding = 2, critChance = 3, dodgePct = 3 },
			mechanics = {
				{ kind = "barrier", id = "i18410_v17_bar", trigger = "on_dodge", durationMs = 4000, pctMaxHp = 6, icdMs = 7000, effect = CONST_ME_MAGIC_BLUE }
			}
		},
		[18] = {
			power = "Prisma Sagrado",
			desc = "[Passivo] +3 Shielding, -5% Dano Recebido, 4% Reflexão Holy em Melee <=2 SQMs (teto 15% HP; 50% PvP) | [Ao sofrer golpe] +1 carga (máx. 3, dura 6.5s, mín. 0.8s/carga); na 3ª gera Barreira de 8% Max HP (máx. 750, dura 4.5s) (Recarga: 5.5s)",
			stats = { shielding = 3, reductionPct = 5, reflectPct = 4 },
			mechanics = {
				{ kind = "charge", id = "i18410_v18_chg", trigger = "hurt", maxStacks = 3, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 5500, climaxType = "barrier", barrierPct = 8, effect = CONST_ME_HOLYDAMAGE }
			}
		}
	},
	[2175] = { -- Spellbook
		[11] = {
			power = "Caderno de Cinzas",
			desc = "[Passivo] +1 ML, +15 Mana/s, +4% Dano Fogo | [Mana >=70%] +5% Dano",
			stats = { ml = 1, manaRegen = 15, firePct = 4, highManaDmgPct = 5 }
		},
		[14] = {
			power = "Caderno de Geada",
			desc = "[Passivo] +1 ML, +15 Mana/s, +4% Dano Gelo, +5% Dano em alvo com Slow",
			stats = { ml = 1, manaRegen = 15, icePct = 4, ccAmpPct = 5 }
		}
	},
	[8900] = { -- Spellbook of Enlightenment
		[11] = {
			power = "Tomo da Clareza",
			desc = "[Passivo] +1 ML | [Mana >=70%] +7% Dano | [Ao usar poção] +120 Mana (Recarga: 8s)",
			stats = { ml = 1, highManaDmgPct = 7, potionExtraMana = 120 }
		},
		[13] = {
			power = "Tomo da Renovação",
			desc = "[Passivo] +1 ML, +16 Mana/s, +6% Eficácia de Curas | [Ao curar] Restaura +40 Mana (Recarga: 2.4s)",
			stats = { ml = 1, manaRegen = 16, healAmpPct = 6 },
			mechanics = {
				{ kind = "mana_refund", id = "i8900_v13_mrf", trigger = "heal", refundMana = 40, icdMs = 2400, effect = CONST_ME_MAGIC_GREEN }
			}
		}
	},
	[8901] = { -- Spellbook of Warding
		[12] = {
			power = "Sigilo de Proteção",
			desc = "[Passivo] +1 ML, -3% Dano Recebido | [Sob Utamo Vita] -8% Dano Recebido",
			stats = { ml = 1, reductionPct = 3, manaShieldEffPct = 8 }
		},
		[14] = {
			power = "Sigilo de Gelo",
			desc = "[Passivo] +1 ML, +7% Res. Gelo | [HP <=45%] -7% Dano Recebido",
			stats = { ml = 1, lowHpDefPct = 7, iceResPct = 7 }
		}
	},
	[8903] = { -- Spellbook of Lost Souls
		[12] = {
			power = "Grimório das Almas",
			desc = "[Passivo] +2 ML, +1 Soul/12s fora de PZ, +5% Dano Death | [Ao abater monstro: 30% chance] +1 Soul (Recarga: 12s)",
			stats = { ml = 2, soulRegen = 1, deathPct = 5, killSoulChance = 30 }
		},
		[13] = {
			power = "Eco dos Antigos",
			desc = "[Passivo] +1 ML, +7% Dano em alvo com DoT | [Ao abater monstro] +110 Mana (Recarga: 1.5s)",
			stats = { ml = 1, dotAmpPct = 7, killHealMana = 110 }
		}
	},
	[8904] = { -- Spellscroll of Prophecies
		[11] = {
			power = "Pergaminho Solar",
			desc = "[Passivo] +2 ML, +3% Chance Crítica, +8% Dano Crítico",
			stats = { ml = 2, critChance = 3, critDamage = 8 }
		},
		[14] = {
			power = "Pergaminho Boreal",
			desc = "[Passivo] +2 ML, +5% Dano Gelo | [Alvo >=4 SQMs] +7% Dano",
			stats = { ml = 2, icePct = 5, sniperPct = 7 }
		}
	},
	[15411] = { -- Depth Scutum
		[13] = {
			power = "Escudo Abissal",
			desc = "[Passivo] +2 ML, +180 Max HP, +5% Eficácia de Curas | [Melee <=1 SQM] -5% Dano Recebido",
			stats = { ml = 2, maxHp = 180, healAmpPct = 5, boxDefPct = 5 }
		},
		[14] = {
			power = "Escudo das Profundezas",
			desc = "[Passivo] +2 ML, +5% Dano Gelo, +8% Res. Gelo | [Sob Utamo Vita] -6% Dano Recebido",
			stats = { ml = 2, icePct = 5, manaShieldEffPct = 6, iceResPct = 8 }
		}
	},
	[22422] = { -- Crude Umbral Spellbook
		[11] = {
			power = "Rascunho Incandescente",
			desc = "[Passivo] +1 ML, +4% Dano Fogo | [Ao acertar Fogo/Físico: 12% chance] Queimadura de 60/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { ml = 1, firePct = 4, burnChance = 12, burnDmg = 60 }
		},
		[12] = {
			power = "Rascunho Sombrío",
			desc = "[Passivo] +1 ML, +14 Mana/s, +4% Dano Death, 2% do dano Death/Energia em Mana (50% PvP)",
			stats = { ml = 1, manaRegen = 14, siphonManaPct = 2, deathPct = 4 }
		}
	},
	[22423] = { -- Umbral Spellbook
		[11] = {
			power = "Códice da Penumbra",
			desc = "[Passivo] +2 ML, +4% Dano Fogo, +4% Dano Energia | [Mana >=70%] +6% Dano",
			stats = { ml = 2, firePct = 4, energyPct = 4, highManaDmgPct = 6 }
		},
		[14] = {
			power = "Códice do Crepúsculo",
			desc = "[Passivo] +2 ML, +5% Dano Gelo | [Ao acertar Gelo/Físico: 14% chance] Slow de -28% por 2.6s (Recarga: 1.8s)",
			stats = { ml = 2, icePct = 5, frostSlowChance = 14, frostSlowPct = 28 }
		}
	},
	[25411] = { -- Book of Lies
		[12] = {
			power = "Tomo da Ilusão",
			desc = "[Passivo] +2 ML, +4% Esquiva (Recarga global 1.2s) | [Sob Utamo Vita] -7% Dano Recebido | [Ao esquivar] +24 Velocidade (2.5s), +3% Max Mana (Recarga: 2s)",
			stats = { ml = 2, manaShieldEffPct = 7, dodgePct = 4 },
			mechanics = {
				{ kind = "dodge_react", id = "i25411_v12_ddg", manaGainPct = 3, hasteSpeed = 24, hasteMs = 2500, icdMs = 2000 }
			}
		},
		[14] = {
			power = "Espelho de Mentiras",
			desc = "[Passivo] +2 ML, +4% Dano Gelo, +4% Esquiva (Recarga global 1.2s) | [Ao esquivar] Barreira de 6% Max HP (teto 15% HP/750, dura 4s; Recarga: 7s)",
			stats = { ml = 2, icePct = 4, dodgePct = 4 },
			mechanics = {
				{ kind = "barrier", id = "i25411_v14_bar", trigger = "on_dodge", durationMs = 4000, pctMaxHp = 6, icdMs = 7000, effect = CONST_ME_ICETORNADO }
			}
		}
	},
	[2539] = { -- Phoenix Shield
		[11] = {
			power = "Plumagem da Fênix",
			desc = "[Passivo] +2 ML, +5% Dano Fogo, +8% Res. Fogo | [Ao sofrer golpe >=12% Max HP deixando HP <=26%] -30% Dano do golpe, limpa Sangramento/Slow e Barreira de 10% Max HP (máx. 750, dura 4.5s; Recarga: 50s)",
			stats = { ml = 2, firePct = 5, fireResPct = 8 },
			mechanics = {
				{ kind = "last_stand", id = "i2539_v11_ls", thresholdPct = 26, hitMitigatePct = 30, cleanse = true, barrierPct = 10, icdMs = 50000, effect = CONST_ME_HITBYFIRE }
			}
		},
		[15] = {
			power = "Asa de Fênix",
			desc = "[Passivo] +2 Distance, +3% Esquiva (Recarga global 1.2s), +8% Res. Fogo | [Ao sofrer golpe >=12% Max HP deixando HP <=26%] -30% Dano do golpe, limpa Sangramento/Slow e Barreira de 10% Max HP (máx. 750, dura 4.5s; Recarga: 50s)",
			stats = { distance = 2, dodgePct = 3, fireResPct = 8 },
			mechanics = {
				{ kind = "last_stand", id = "i2539_v15_ls", thresholdPct = 26, hitMitigatePct = 30, cleanse = true, barrierPct = 10, icdMs = 50000, effect = CONST_ME_HITBYFIRE }
			}
		}
	},
	[2542] = { -- Tempest Shield
		[11] = {
			power = "Olho da Tempestade",
			desc = "[Passivo] +2 ML, +5% Dano Energia, +8% Res. Energia | [Ao acertar Energia/Físico: 12% chance] Raio em até 2 monstros (2 SQMs) por 70 Energia (Recarga: 1.6s)",
			stats = { ml = 2, energyPct = 5, energyResPct = 8, chainShockChance = 12, chainShockDmg = 70 }
		},
		[14] = {
			power = "Muralha da Tormenta",
			desc = "[Passivo] +2 ML, +4% Dano Gelo, +7% Res. Energia | [Ao sofrer golpe Físico <=2 SQMs] Contra-golpe Energia (55 + 1.7x ML; aplica -25% Slow (2.2s); 50% PvP; Recarga: 2.2s)",
			stats = { ml = 2, icePct = 4, energyResPct = 7 },
			mechanics = {
				{ kind = "shield_counter", id = "i2542_v14_cnt", baseDmg = 55, scaleStat = "ml", scaleMult = 1.7, applySlow = true, icdMs = 2200, dmgType = COMBAT_ENERGYDAMAGE, effect = CONST_ME_ENERGYHIT }
			}
		}
	},
	[6391] = { -- Nightmare Shield
		[12] = {
			power = "Escudo do Pesadelo",
			desc = "[Passivo] +2 ML, +5% Dano Death, +8% Res. Death | [Ao acertar Death/Energia/Físico: 12% chance] Maldição de 60/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { ml = 2, deathPct = 5, deathResPct = 8, curseChance = 12, curseDmg = 60 }
		},
		[17] = {
			power = "Pavês do Pesadelo",
			desc = "[Passivo] +3 Shielding, +5% Dano em alvo <=40% HP | [HP <=50%] +6% Dano | [Trade-off] +3% Dano Recebido",
			stats = { shielding = 3, executePct = 5, lowHpOffPct = 6, berserkTakenPct = 3 }
		}
	},
	[6433] = { -- Necromancer Shield
		[12] = {
			power = "Égide Necromântica",
			desc = "[Passivo] +2 ML, 2% do dano Death/Energia em Mana (50% PvP), +8% Res. Death | [Ao sofrer golpe com HP <=65%: 25% chance] Restaura +3% Max Mana (Recarga: 2.4s)",
			stats = { ml = 2, siphonManaPct = 2, deathResPct = 8 },
			mechanics = {
				{ kind = "vital_leech_proc", id = "i6433_v12_vit", trigger = "hurt", chance = 25, hpBelowPct = 65, manaPctMaxMana = 3, icdMs = 2400, effect = CONST_ME_MORTAREA }
			}
		},
		[13] = {
			power = "Escudo Funéreo",
			desc = "[Passivo] +1 ML, +7% Res. Terra | [Ao abater monstro] +180 HP, +120 Mana (Recarga: 1.5s)",
			stats = { ml = 1, earthResPct = 7, killHealHp = 180, killHealMana = 120 }
		}
	},
	[2534] = { -- Vampire Shield
		[12] = {
			power = "Barreira Vampírica",
			desc = "[Passivo] +1 ML, +3% Life Leech, +6% Res. Death | [Ao acertar: 25% chance] Restaura +2% Max HP (Recarga: 2.4s)",
			stats = { ml = 1, lifeLeech = 3, deathResPct = 6 },
			mechanics = {
				{ kind = "vital_leech_proc", id = "i2534_v12_vit", trigger = "hit", chance = 25, hpBelowPct = 100, healPctMaxHp = 2, icdMs = 2400, effect = CONST_ME_MAGIC_RED }
			}
		},
		[17] = {
			power = "Sede Carmesim",
			desc = "[Passivo] +2 Shielding, +4% Life Leech | [Ao abater monstro] +200 HP (Recarga: 1.5s)",
			stats = { shielding = 2, lifeLeech = 4, killHealHp = 200 }
		}
	},
	[2536] = { -- Medusa Shield
		[13] = {
			power = "Olhar Petrificante",
			desc = "[Passivo] +1 ML, +5% Dano Terra, +7% Dano em alvo com Slow | [Ao sofrer golpe Físico <=2 SQMs] Contra-golpe Terra (55 + 1.6x ML; aplica -25% Slow (2.2s); 50% PvP; Recarga: 2.3s)",
			stats = { ml = 1, earthPct = 5, ccAmpPct = 7 },
			mechanics = {
				{ kind = "shield_counter", id = "i2536_v13_cnt", baseDmg = 55, scaleStat = "ml", scaleMult = 1.6, applySlow = true, icdMs = 2300, dmgType = COMBAT_EARTHDAMAGE, effect = CONST_ME_GREEN_RINGS }
			}
		},
		[16] = {
			power = "Escama de Górgona",
			desc = "[Passivo] +2 Shielding, +8% Res. Terra | [Melee <=1 SQM] -5% Dano Recebido | [Ao sofrer golpe Físico <=2 SQMs] Contra-golpe Terra (55 + 1.8x Shielding; aplica -25% Slow (2.2s); 50% PvP; Recarga: 2.3s)",
			stats = { shielding = 2, boxDefPct = 5, earthResPct = 8 },
			mechanics = {
				{ kind = "shield_counter", id = "i2536_v16_cnt", baseDmg = 55, scaleStat = "shielding", scaleMult = 1.8, applySlow = true, icdMs = 2300, dmgType = COMBAT_EARTHDAMAGE, effect = CONST_ME_GREEN_RINGS }
			}
		}
	},
	[2537] = { -- Amazon Shield
		[15] = {
			power = "Broquel das Amazonas",
			desc = "[Passivo] +2 Distance, +14 Velocidade, +4% Esquiva (Recarga global 1.2s) | [Ao esquivar] +22 Velocidade (2.5s) (Recarga: 2s)",
			stats = { distance = 2, speed = 14, dodgePct = 4 },
			mechanics = {
				{ kind = "dodge_react", id = "i2537_v15_ddg", hasteSpeed = 22, hasteMs = 2500, icdMs = 2000 }
			}
		},
		[16] = {
			power = "Escudo Amazônico",
			desc = "[Passivo] +3 Shielding, +4% Esquiva (Recarga global 1.2s), +5% Res. Física",
			stats = { shielding = 3, dodgePct = 4, physResPct = 5 }
		}
	},
	[2517] = { -- Shield of Honour
		[15] = {
			power = "Voto de Honra",
			desc = "[Passivo] +2 Distance, +5% Dano Holy, +6% Res. Holy",
			stats = { distance = 2, holyPct = 5, holyResPct = 6 }
		},
		[18] = {
			power = "Juramento de Honra",
			desc = "[Passivo] +3 Shielding, +200 Max HP, 4% Reflexão Holy em Melee <=2 SQMs (teto 15% HP; 50% PvP)",
			stats = { shielding = 3, maxHp = 200, reflectPct = 4 }
		}
	},
	[2516] = { -- Dragon Shield
		[15] = {
			power = "Escama de Dragão",
			desc = "[Passivo] +2 Shielding, +8% Res. Fogo | [Ao acertar Fogo/Físico: 12% chance] Queimadura de 60/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { shielding = 2, fireResPct = 8, burnChance = 12, burnDmg = 60 }
		},
		[17] = {
			power = "Mordida Dracônica",
			desc = "[Passivo] +2 Melee (Sword/Axe/Club), +6% Res. Fogo | [Ao acertar Fogo/Físico: 14% chance] Queimadura de 65/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { melee = 2, fireResPct = 6, burnChance = 14, burnDmg = 65 }
		}
	},
	[2519] = { -- Crown Shield
		[15] = {
			power = "Selo da Coroa",
			desc = "[Passivo] +2 Distance, +10% Cura/Mana de Poções, +4% Dano extra Holy em golpe Físico puro (50% PvP)",
			stats = { distance = 2, potionAmpPct = 10, holyProcPct = 4 }
		},
		[16] = {
			power = "Escudo Real",
			desc = "[Passivo] +3 Shielding, -4% Dano Recebido | [Ao usar poção] Barreira de 5% Max HP fora de PZ (máx. 750, dura 4.5s) (Recarga: 8s)",
			stats = { shielding = 3, reductionPct = 4, potionBarrierPct = 5 }
		}
	},
	[2528] = { -- Tower Shield
		[16] = {
			power = "Torre de Cerco",
			desc = "[Passivo] +3 Shielding | [HP <=45%] -7% Dano Recebido | [Melee <=1 SQM] -6% Dano Recebido",
			stats = { shielding = 3, lowHpDefPct = 7, boxDefPct = 6 }
		},
		[18] = {
			power = "Torre Inexpugnável",
			desc = "[Passivo] +3 Shielding, +220 Max HP, -4% Dano Recebido",
			stats = { shielding = 3, maxHp = 220, reductionPct = 4 }
		}
	},
	[2535] = { -- Castle Shield
		[16] = {
			power = "Bastilha Portátil",
			desc = "[Passivo] +3 Shielding, +6% Res. Física | [Ao usar poção] +180 HP (Recarga: 8s)",
			stats = { shielding = 3, physResPct = 6, potionExtraHp = 180 }
		},
		[18] = {
			power = "Muralha da Cidadela",
			desc = "[Passivo] +3 Shielding, 4% Reflexão Holy em Melee <=2 SQMs (teto 15% HP; 50% PvP) | [Melee <=1 SQM] -5% Dano Recebido",
			stats = { shielding = 3, boxDefPct = 5, reflectPct = 4 }
		}
	},
	[2538] = { -- Eagle Shield
		[15] = {
			power = "Olho de Águia",
			desc = "[Passivo] +2 Distance, +3% Chance Crítica | [Alvo >=4 SQMs] +7% Dano",
			stats = { distance = 2, critChance = 3, sniperPct = 7 }
		}
	},
	[2515] = { -- Guardian Shield
		[16] = {
			power = "Guarda Silenciosa",
			desc = "[Passivo] +2 Shielding, -4% Dano Recebido, +6% Res. Holy",
			stats = { shielding = 2, reductionPct = 4, holyResPct = 6 }
		},
		[18] = {
			power = "Vigilância Eterna",
			desc = "[Passivo] +3 Shielding | [HP <=45%] -8% Dano Recebido",
			stats = { shielding = 3, lowHpDefPct = 8 }
		}
	},
	[2518] = { -- Bonelord Shield
		[12] = {
			power = "Olhos do Observador",
			desc = "[Passivo] +1 ML, +15 Mana/s, +4% Dano Energia, 2% do dano Death/Energia em Mana (50% PvP)",
			stats = { ml = 1, manaRegen = 15, siphonManaPct = 2, energyPct = 4 }
		},
		[14] = {
			power = "Vigília Ocular",
			desc = "[Passivo] +1 ML, +14 Mana/s, +4% Dano Gelo | [Alvo >=4 SQMs] +6% Dano",
			stats = { ml = 1, manaRegen = 14, icePct = 4, sniperPct = 6 }
		}
	},
	[8905] = { -- Rainbow Shield
		[17] = {
			power = "Prisma Espectral",
			desc = "[Passivo] +3 Shielding, +8% Dano Crítico | [Ao acertar] +1 carga (máx. 4, dura 6.5s, mín. 0.8s/carga); na 4ª explode Energia 3x3 (115 + 1.5x Melee no alvo; 75% em até 3 monstros adjacentes; 50% PvP) (Recarga: 4.8s)",
			stats = { shielding = 3, critDamage = 8 },
			mechanics = {
				{ kind = "charge", id = "i8905_v17_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 4800, climaxType = "area_burst", baseDmg = 115, scaleStat = "melee", scaleMult = 1.5, dmgType = COMBAT_ENERGYDAMAGE, effect = CONST_ME_ENERGYHIT }
			}
		},
		[18] = {
			power = "Refração Absoluta",
			desc = "[Passivo] +3 Shielding, +5% Res. Fogo, +5% Res. Gelo, +5% Res. Energia",
			stats = { shielding = 3, fireResPct = 5, iceResPct = 5, energyResPct = 5 }
		}
	},
	[15453] = { -- Warrior's Shield
		[17] = {
			power = "Aparo de Guerra",
			desc = "[Passivo] +2 Melee (Sword/Axe/Club), +2 Shielding | [Alvo <=1 SQM] +6% Dano",
			stats = { melee = 2, shielding = 2, closeRangePct = 6 }
		},
		[18] = {
			power = "Escudo do Veterano",
			desc = "[Passivo] +3 Shielding, +180 Max HP | [Melee <=1 SQM] -5% Dano Recebido",
			stats = { shielding = 3, maxHp = 180, boxDefPct = 5 }
		}
	},
	[15491] = { -- Carapace Shield
		[13] = {
			power = "Quitina Protetora",
			desc = "[Passivo] +1 ML, +8% Res. Terra | [Melee <=1 SQM] -5% Dano Recebido",
			stats = { ml = 1, boxDefPct = 5, earthResPct = 8 }
		},
		[16] = {
			power = "Carapaça Blindada",
			desc = "[Passivo] +3 Shielding, -3% Dano Recebido, +6% Res. Física",
			stats = { shielding = 3, reductionPct = 3, physResPct = 6 }
		}
	},
	[21697] = { -- Runic Ice Shield
		[14] = {
			power = "Runa Permafrost",
			desc = "[Passivo] +1 ML, +5% Dano Gelo, +8% Res. Gelo | [Ao acertar Gelo/Físico: 14% chance] Slow de -28% por 2.6s (Recarga: 1.8s)",
			stats = { ml = 1, icePct = 5, iceResPct = 8, frostSlowChance = 14, frostSlowPct = 28 }
		},
		[18] = {
			power = "Égide Rúnica Gélida",
			desc = "[Passivo] +3 Shielding, +7% Res. Gelo | [Ao sofrer golpe Físico <=2 SQMs] Contra-golpe Gelo (55 + 2x Shielding; aplica -25% Slow (2.2s); 50% PvP; Recarga: 2.3s)",
			stats = { shielding = 3, iceResPct = 7 },
			mechanics = {
				{ kind = "shield_counter", id = "i21697_v18_cnt", baseDmg = 55, scaleStat = "shielding", scaleMult = 2, applySlow = true, icdMs = 2300, dmgType = COMBAT_ICEDAMAGE, effect = CONST_ME_ICETORNADO }
			}
		}
	},
	[21707] = { -- Haunted Mirror Piece
		[12] = {
			power = "Reflexo Sombrio",
			desc = "[Passivo] +1 ML, +3% Esquiva (Recarga global 1.2s), 5% Reflexão Holy em Melee <=2 SQMs (teto 15% HP; 50% PvP), +6% Res. Death",
			stats = { ml = 1, reflectPct = 5, dodgePct = 3, deathResPct = 6 }
		},
		[15] = {
			power = "Estilhaço Refratário",
			desc = "[Passivo] +1 Distance, +4% Esquiva (Recarga global 1.2s), 4% Reflexão Holy em Melee <=2 SQMs (teto 15% HP; 50% PvP)",
			stats = { distance = 1, reflectPct = 4, dodgePct = 4 }
		}
	},
	[25414] = { -- Death Gaze
		[12] = {
			power = "Olhar da Morte",
			desc = "[Passivo] +2 ML, +5% Dano Death, +5% Dano em alvo <=40% HP | [Ao acertar Death/Energia/Físico: 12% chance] Maldição de 65/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { ml = 2, deathPct = 5, executePct = 5, curseChance = 12, curseDmg = 65 }
		},
		[17] = {
			power = "Fita da Ruína",
			desc = "[Passivo] +2 Shielding, +6% Dano em alvo <=40% HP | [Ao acertar Físico: 12% chance] Sangramento de 75/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { shielding = 2, executePct = 6, bleedChance = 12, bleedDmg = 75 }
		}
	},
	[20090] = { -- Spike Shield
		[17] = {
			power = "Espinhos de Ferro",
			desc = "[Passivo] +2 Shielding, 5% Reflexão Holy em Melee <=2 SQMs (teto 15% HP; 50% PvP) | [Ao acertar Físico: 14% chance] Sangramento de 70/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { shielding = 2, reflectPct = 5, bleedChance = 14, bleedDmg = 70 }
		},
		[18] = {
			power = "Contra-Espinho",
			desc = "[Passivo] +3 Shielding, 5% Reflexão Holy em Melee <=2 SQMs (teto 15% HP; 50% PvP) | [Ao sofrer golpe Físico <=2 SQMs] Contra-golpe Físico (60 + 2x Shielding; 50% PvP; Recarga: 2.1s)",
			stats = { shielding = 3, reflectPct = 5 },
			mechanics = {
				{ kind = "shield_counter", id = "i20090_v18_cnt", baseDmg = 60, scaleStat = "shielding", scaleMult = 2, icdMs = 2100, dmgType = COMBAT_PHYSICALDAMAGE, effect = CONST_ME_DRAWBLOOD }
			}
		}
	},
	[23546] = { -- Mino Shield
		[16] = {
			power = "Bastião do Labirinto",
			desc = "[Passivo] +3 Shielding, +160 Max HP | [Alvo <=1 SQM] +6% Dano",
			stats = { shielding = 3, maxHp = 160, closeRangePct = 6 }
		},
		[17] = {
			power = "Investida do Minotauro",
			desc = "[Passivo] +2 Melee (Sword/Axe/Club), +2 Shielding | [Ao abater monstro] +180 HP (Recarga: 1.5s)",
			stats = { melee = 2, shielding = 2, killHealHp = 180 }
		}
	},
	[2533] = { -- Griffin Shield
		[11] = {
			power = "Escudo do Grifo Solar",
			desc = "[Passivo] +1 ML, +12 Velocidade, +4% Dano Fogo, +3% Esquiva (Recarga global 1.2s)",
			stats = { ml = 1, speed = 12, firePct = 4, dodgePct = 3 }
		},
		[15] = {
			power = "Asa do Grifo",
			desc = "[Passivo] +2 Distance, +15 Velocidade, +3% Esquiva (Recarga global 1.2s)",
			stats = { distance = 2, speed = 15, dodgePct = 3 }
		}
	},
	[2527] = { -- Rose Shield
		[11] = {
			power = "Rosa das Chamas",
			desc = "[Passivo] +1 ML, +130 Max HP, +10% Cura/Mana de Poções, +4% Dano Fogo",
			stats = { ml = 1, maxHp = 130, potionAmpPct = 10, firePct = 4 }
		},
		[13] = {
			power = "Escudo da Rosa",
			desc = "[Passivo] +1 ML, +6% Eficácia de Curas, +4% Dano Terra",
			stats = { ml = 1, healAmpPct = 6, earthPct = 4 }
		}
	},
	[2532] = { -- Ancient Shield
		[12] = {
			power = "Escudo Ancestral",
			desc = "[Passivo] +1 ML, +7% Res. Death | [Sob Utamo Vita] -6% Dano Recebido",
			stats = { ml = 1, manaShieldEffPct = 6, deathResPct = 7 }
		},
		[14] = {
			power = "Relíquia Gélida",
			desc = "[Passivo] +1 ML, +15 Mana/s, +4% Dano Gelo",
			stats = { ml = 1, manaRegen = 15, icePct = 4 }
		}
	},
	[2521] = { -- Dark Shield
		[11] = {
			power = "Escudo de Obsidiana",
			desc = "[Passivo] +1 ML, +7% Res. Fogo | [HP <=45%] -6% Dano Recebido",
			stats = { ml = 1, lowHpDefPct = 6, fireResPct = 7 }
		},
		[13] = {
			power = "Aparo das Sombras",
			desc = "[Passivo] +1 ML, +7% Res. Death | [Melee <=1 SQM] -5% Dano Recebido",
			stats = { ml = 1, boxDefPct = 5, deathResPct = 7 }
		}
	},
	[2541] = { -- Bone Shield
		[12] = {
			power = "Escudo de Ossos",
			desc = "[Passivo] +1 ML, +4% Dano Death | [Ao abater monstro] +140 HP (Recarga: 1.5s)",
			stats = { ml = 1, deathPct = 4, killHealHp = 140 }
		},
		[14] = {
			power = "Ossário Congelado",
			desc = "[Passivo] +1 ML, +7% Res. Gelo | [Ao abater monstro] +100 Mana (Recarga: 1.5s)",
			stats = { ml = 1, iceResPct = 7, killHealMana = 100 }
		}
	},
	[7460] = { -- Norse Shield
		[14] = {
			power = "Escudo Nórdico",
			desc = "[Passivo] +1 ML, +4% Dano Gelo, +7% Res. Gelo | [HP <=45%] -6% Dano Recebido",
			stats = { ml = 1, icePct = 4, lowHpDefPct = 6, iceResPct = 7 }
		},
		[18] = {
			power = "Bastião Nórdico",
			desc = "[Passivo] +3 Shielding, +160 Max HP, +8% Res. Gelo",
			stats = { shielding = 3, maxHp = 160, iceResPct = 8 }
		}
	},
	-- === ELMOS ===
	[9778] = { -- Yalahari Mask
		[11] = {
			power = "Mente Incandescente",
			desc = "[Passivo] +1 ML, +5% Dano Fogo | [Ao atacar] Restaura +40 Mana (Recarga: 2.2s)",
			stats = { ml = 1, firePct = 5 },
			mechanics = {
				{ kind = "mana_refund", id = "i9778_v11_mrf", trigger = "attack", refundMana = 40, icdMs = 2200, effect = CONST_ME_MAGIC_BLUE }
			}
		},
		[12] = {
			power = "Mente Abissal",
			desc = "[Passivo] +1 ML | [Mana >=70%] +8% Dano | [Sob Utamo Vita] -7% Dano Recebido",
			stats = { ml = 1, manaShieldEffPct = 7, highManaDmgPct = 8 }
		}
	},
	[12645] = { -- Elite Draken Helmet
		[15] = {
			power = "Olho do Dragão",
			desc = "[Passivo] +2 Distance, +3% Chance Crítica | [Alvo >=4 SQMs] +6% Dano",
			stats = { distance = 2, critChance = 3, sniperPct = 6 }
		},
		[16] = {
			power = "Elmo Dracônico",
			desc = "[Passivo] +2 Distance, +7% Res. Fogo | [Melee <=1 SQM] -5% Dano Recebido",
			stats = { distance = 2, boxDefPct = 5, fireResPct = 7 }
		}
	},
	[18403] = { -- Prismatic Helmet
		[17] = {
			power = "Viseira Prismática",
			desc = "[Passivo] +2 Melee (Sword/Axe/Club), +3% Chance Crítica, +9% Pen. Armadura",
			stats = { melee = 2, critChance = 3, armorPenPct = 9 }
		},
		[18] = {
			power = "Elmo da Guarda",
			desc = "[Passivo] +2 Shielding, -3% Dano Recebido | [HP <=45%] -7% Dano Recebido | [Melee <=1 SQM] -5% Dano Recebido",
			stats = { shielding = 2, reductionPct = 3, lowHpDefPct = 7, boxDefPct = 5 }
		}
	},
	[2493] = { -- Demon Helmet
		[17] = {
			power = "Fúria Demoníaca",
			desc = "[Passivo] +2 Melee (Sword/Axe/Club), +5% Dano em alvo <=40% HP | [HP <=50%] +8% Dano | [Trade-off] +4% Dano Recebido",
			stats = { melee = 2, executePct = 5, lowHpOffPct = 8, berserkTakenPct = 4 }
		},
		[18] = {
			power = "Chifres da Fortaleza",
			desc = "[Passivo] +2 Shielding, +180 Max HP, +7% Res. Fogo",
			stats = { shielding = 2, maxHp = 180, fireResPct = 7 }
		}
	},
	[11302] = { -- Zaoan Helmet
		[18] = {
			power = "Capacete Imperial",
			desc = "[Passivo] +2 Shielding, -3% Dano Recebido | [Ao sofrer golpe: 30% chance] Restaura +2% Max HP e +2% Max Mana (Recarga: 2.5s)",
			stats = { shielding = 2, reductionPct = 3 },
			mechanics = {
				{ kind = "vital_leech_proc", id = "i11302_v18_vit", trigger = "hurt", chance = 30, hpBelowPct = 100, healPctMaxHp = 2, manaPctMaxMana = 2, icdMs = 2500, effect = CONST_ME_MAGIC_GREEN }
			}
		}
	},
	[32414] = { -- Falcon Circlet
		[11] = {
			power = "Coroa da Chama",
			desc = "[Passivo] +2 ML, +4% Dano Fogo | [Ao acertar] Marca Solar (+8% dano Fogo no alvo, dura 4s; Recarga: 3.5s)",
			stats = { ml = 2, firePct = 4 },
			mechanics = {
				{ kind = "elemental_mark", id = "i32414_v11_mrk", markKind = "fire", bonusPct = 8, durationSec = 4, icdMs = 3500, effect = CONST_ME_HITBYFIRE }
			}
		},
		[12] = {
			power = "Diadema do Vazio",
			desc = "[Passivo] +2 ML, +5% Dano Death | [Ao sofrer golpe sob Utamo Vita] Barreira de 6% Max HP (máx. 750, dura 4s) (Recarga: 3s)",
			stats = { ml = 2, deathPct = 5 },
			mechanics = {
				{ kind = "mana_shield_absorb", id = "i32414_v12_msa", convertBarrierPct = 6, icdMs = 3000, effect = CONST_ME_MORTAREA }
			}
		}
	},
	[32415] = { -- Falcon Coif
		[15] = {
			power = "Visor Celestial",
			desc = "[Passivo] +2 Distance, +4% Chance Crítica | [Ao acertar] Pulso Vital em aliado ferido a 4 SQMs: cura 105 + 1.3x Distance (50% solo; Recarga: 4.5s)",
			stats = { distance = 2, critChance = 4 },
			mechanics = {
				{ kind = "ally_pulse", id = "i32415_v15_pls", trigger = "hit", healBase = 105, scaleStat = "distance", scaleMult = 1.3, soloFactor = 0.5, radius = 4, icdMs = 4500, effect = CONST_ME_HOLYAREA }
			}
		},
		[16] = {
			power = "Elmo Sentinela",
			desc = "[Passivo] +2 Distance, +2 Shielding, -3% Dano Recebido | [Melee <=1 SQM] -6% Dano Recebido",
			stats = { distance = 2, shielding = 2, reductionPct = 3, boxDefPct = 6 }
		}
	},
	[30882] = { -- Gnome Helmet
		[11] = {
			power = "Viseira Ígnea",
			desc = "[Passivo] +2 ML, +4% Dano Energia, +7% Res. Fogo | [Mana >=70%] +6% Dano",
			stats = { ml = 2, energyPct = 4, highManaDmgPct = 6, fireResPct = 7 }
		},
		[12] = {
			power = "Coroa Entrópica",
			desc = "[Passivo] +2 ML, +5% Dano Energia, +6% Res. Energia | [Ao acertar Energia/Físico: 10% chance] Raio em até 2 monstros (2 SQMs) por 65 Energia (Recarga: 1.6s)",
			stats = { ml = 2, energyPct = 5, energyResPct = 6, chainShockChance = 10, chainShockDmg = 65 }
		},
		[13] = {
			power = "Elmo Telúrico",
			desc = "[Passivo] +2 ML, +5% Dano Terra, +8% Dano em alvo com DoT",
			stats = { ml = 2, earthPct = 5, dotAmpPct = 8 }
		},
		[14] = {
			power = "Elmo Criogênico",
			desc = "[Passivo] +2 ML, +4% Dano Gelo, +6% Dano em alvo com Slow, +7% Res. Gelo",
			stats = { ml = 2, icePct = 4, ccAmpPct = 6, iceResPct = 7 }
		},
		[15] = {
			power = "Visor Voltaico",
			desc = "[Passivo] +2 Distance, +4% Dano Energia | [Ao acertar Energia/Físico: 12% chance] Raio em até 2 monstros (2 SQMs) por 70 Energia (Recarga: 1.6s)",
			stats = { distance = 2, energyPct = 4, chainShockChance = 12, chainShockDmg = 70 }
		}
	},
	[5903] = { -- Ferumbras' Hat
		[11] = {
			power = "Coroa do Arquimago",
			desc = "[Passivo] +3 ML, +10% Dano Crítico | [Mana >=70%] +10% Dano | [Trade-off] +4% Dano Recebido",
			stats = { ml = 3, critDamage = 10, highManaDmgPct = 10, berserkTakenPct = 4 }
		},
		[12] = {
			power = "Soberania do Vazio",
			desc = "[Passivo] +3 ML | [Sob Utamo Vita] -10% Dano Recebido | [Ao atacar] Restaura +60 Mana (Recarga: 2s)",
			stats = { ml = 3, manaShieldEffPct = 10 },
			mechanics = {
				{ kind = "mana_refund", id = "i5903_v12_mrf", trigger = "attack", refundMana = 60, icdMs = 2000, effect = CONST_ME_MAGIC_BLUE }
			}
		}
	},
	[27756] = { -- Porcelain Mask
		[13] = {
			power = "Máscara de Jade",
			desc = "[Passivo] +2 ML, +8% Eficácia de Curas | [Ao curar] Pulso Vital em aliado ferido a 4 SQMs: cura 130 + 1.5x ML (50% solo; Recarga: 4s)",
			stats = { ml = 2, healAmpPct = 8 },
			mechanics = {
				{ kind = "ally_pulse", id = "i27756_v13_pls", trigger = "heal", healBase = 130, scaleStat = "ml", scaleMult = 1.5, soloFactor = 0.5, radius = 4, icdMs = 4000, effect = CONST_ME_MAGIC_GREEN }
			}
		},
		[14] = {
			power = "Porcelana Gélida",
			desc = "[Passivo] +2 ML, +5% Dano Gelo, +8% Dano em alvo com Slow",
			stats = { ml = 2, icePct = 5, ccAmpPct = 8 }
		}
	},
	[25410] = { -- Visage of the End Days
		[17] = {
			power = "Semblante do Carrasco",
			desc = "[Passivo] +2 Melee (Sword/Axe/Club), +10% Dano Crítico | [Ao abater monstro] +250 HP, +100 Mana (Recarga: 1.5s)",
			stats = { melee = 2, critDamage = 10, killHealHp = 250, killHealMana = 100 }
		},
		[18] = {
			power = "Semblante da Fortaleza",
			desc = "[Passivo] +3 Shielding | [HP <=45%] -10% Dano Recebido | [Ao sofrer golpe Físico <=2 SQMs] Contra-golpe Físico (60 + 2x Shielding; 50% PvP; Recarga: 2.2s)",
			stats = { shielding = 3, lowHpDefPct = 10 },
			mechanics = {
				{ kind = "shield_counter", id = "i25410_v18_cnt", baseDmg = 60, scaleStat = "shielding", scaleMult = 2, icdMs = 2200, dmgType = COMBAT_PHYSICALDAMAGE, effect = CONST_ME_HITAREA }
			}
		}
	},
	[2498] = { -- Royal Helmet
		[15] = {
			power = "Elmo da Coroa",
			desc = "[Passivo] +2 Distance, +5% Dano Holy | [Mana >=70%] +6% Dano",
			stats = { distance = 2, holyPct = 5, highManaDmgPct = 6 }
		},
		[18] = {
			power = "Comandante Real",
			desc = "[Passivo] +150 Max HP, +5% Eficácia de Curas, -3% Dano Recebido | [Melee <=1 SQM] -6% Dano Recebido",
			stats = { maxHp = 150, healAmpPct = 5, reductionPct = 3, boxDefPct = 6 }
		}
	},
	[15408] = { -- Depth Galea
		[14] = {
			power = "Elmo Abissal",
			desc = "[Passivo] +1 ML, +18 Mana/s, +6% Dano Gelo, +5% Dano em alvo com Slow",
			stats = { ml = 1, manaRegen = 18, icePct = 6, ccAmpPct = 5 }
		},
		[16] = {
			power = "Escafandro Blindado",
			desc = "[Passivo] +150 Max HP, -4% Dano Recebido, +7% Res. Gelo | [HP <=45%] -6% Dano Recebido",
			stats = { maxHp = 150, reductionPct = 4, lowHpDefPct = 6, iceResPct = 7 }
		}
	},
	[2471] = { -- Golden Helmet
		[15] = {
			power = "Elmo Dourado Real",
			desc = "[Passivo] +2 Distance, +7% Dano Crítico, +4% Dano extra Holy em golpe Físico puro (50% PvP)",
			stats = { distance = 2, critDamage = 7, holyProcPct = 4 }
		},
		[18] = {
			power = "Coroa Dourada",
			desc = "[Passivo] +3 Shielding, +240 Max HP, +7% Res. Holy",
			stats = { shielding = 3, maxHp = 240, holyResPct = 7 }
		}
	},
	[2474] = { -- Winged Helmet
		[14] = {
			power = "Asas Boreais",
			desc = "[Passivo] +1 ML, +22 Velocidade, +4% Esquiva (Recarga global 1.2s) | [Alvo >=4 SQMs] +6% Dano",
			stats = { ml = 1, speed = 22, dodgePct = 4, sniperPct = 6 }
		},
		[15] = {
			power = "Elmo Alado",
			desc = "[Passivo] +2 Distance, +22 Velocidade, +4% Esquiva (Recarga global 1.2s)",
			stats = { distance = 2, speed = 22, dodgePct = 4 }
		}
	},
	[2496] = { -- Horned Helmet
		[17] = {
			power = "Elmo Chifrudo",
			desc = "[Passivo] +2 Melee (Sword/Axe/Club), +9% Pen. Armadura | [Alvo <=1 SQM] +7% Dano",
			stats = { melee = 2, armorPenPct = 9, closeRangePct = 7 }
		},
		[18] = {
			power = "Vanguarda Chifruda",
			desc = "[Passivo] +2 Shielding, +200 Max HP, 4% Reflexão Holy em Melee <=2 SQMs (teto 15% HP; 50% PvP)",
			stats = { shielding = 2, maxHp = 200, reflectPct = 4 }
		}
	},
	[2342] = { -- Helmet of the Ancients
		[16] = {
			power = "Coroa dos Antigos",
			desc = "[Passivo] +2 Distance, -4% Dano Recebido, +7% Res. Death",
			stats = { distance = 2, reductionPct = 4, deathResPct = 7 }
		}
	},
	[2506] = { -- Dragon Scale Helmet
		[16] = {
			power = "Elmo de Escama Dracônica",
			desc = "[Passivo] +2 Shielding, +180 Max HP, +8% Res. Fogo",
			stats = { shielding = 2, maxHp = 180, fireResPct = 8 }
		},
		[17] = {
			power = "Fúria Escamada",
			desc = "[Passivo] +2 Melee (Sword/Axe/Club), +5% Dano Fogo | [Ao acertar Fogo/Físico: 14% chance] Queimadura de 65/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { melee = 2, firePct = 5, burnChance = 14, burnDmg = 65 }
		}
	},
	[8820] = { -- Mage Hat
		[11] = {
			power = "Chapéu Incandescente",
			desc = "[Passivo] +2 ML, +5% Dano Fogo | [Ao acertar Fogo/Físico: 12% chance] Queimadura de 60/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { ml = 2, firePct = 5, burnChance = 12, burnDmg = 60 }
		},
		[12] = {
			power = "Chapéu do Vazio",
			desc = "[Passivo] +2 ML, +5% Dano Death, 2% do dano Death/Energia em Mana (50% PvP)",
			stats = { ml = 2, siphonManaPct = 2, deathPct = 5 }
		}
	},
	[2662] = { -- Magician Hat
		[13] = {
			power = "Chapéu do Mágico",
			desc = "[Passivo] +2 ML, +15 Mana/s, +6% Eficácia de Curas",
			stats = { ml = 2, manaRegen = 15, healAmpPct = 6 }
		},
		[14] = {
			power = "Chapéu da Geada",
			desc = "[Passivo] +2 ML, +5% Dano Gelo | [Alvo >=4 SQMs] +6% Dano",
			stats = { ml = 2, icePct = 5, sniperPct = 6 }
		}
	},
	[2663] = { -- Mystic Turban
		[11] = {
			power = "Turbante Místico",
			desc = "[Passivo] +1 ML, +18 Mana/s | [Mana >=70%] +6% Dano",
			stats = { ml = 1, manaRegen = 18, highManaDmgPct = 6 }
		},
		[12] = {
			power = "Turbante Etéreo",
			desc = "[Passivo] +1 ML, +16 Mana/s | [Sob Utamo Vita] -8% Dano Recebido",
			stats = { ml = 1, manaRegen = 16, manaShieldEffPct = 8 }
		}
	},
	[2499] = { -- Amazon Helmet
		[15] = {
			power = "Elmo das Amazonas",
			desc = "[Passivo] +2 Distance, +4% Esquiva (Recarga global 1.2s) | [Alvo >=4 SQMs] +6% Dano",
			stats = { distance = 2, dodgePct = 4, sniperPct = 6 }
		},
		[16] = {
			power = "Diadema Amazônico",
			desc = "[Passivo] +2 Distance, +4% Esquiva (Recarga global 1.2s) | [Ao esquivar] +22 Velocidade (2.5s) (Recarga: 2s)",
			stats = { distance = 2, dodgePct = 4 },
			mechanics = {
				{ kind = "dodge_react", id = "i2499_v16_ddg", hasteSpeed = 22, hasteMs = 2500, icdMs = 2000 }
			}
		}
	},
	[2501] = { -- Ceremonial Mask
		[12] = {
			power = "Máscara Ritual",
			desc = "[Passivo] +2 ML, +5% Dano Death | [Ao acertar Death/Energia/Físico: 12% chance] Maldição de 60/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { ml = 2, deathPct = 5, curseChance = 12, curseDmg = 60 }
		},
		[13] = {
			power = "Máscara Xamânica",
			desc = "[Passivo] +2 ML, +1 Soul/12s fora de PZ, +7% Eficácia de Curas",
			stats = { ml = 2, soulRegen = 1, healAmpPct = 7 }
		}
	},
	[5741] = { -- Skull Helmet
		[12] = {
			power = "Crânio Arcano",
			desc = "[Passivo] +1 ML, +5% Dano Death | [Ao abater monstro] +120 Mana (Recarga: 1.5s)",
			stats = { ml = 1, deathPct = 5, killHealMana = 120 }
		},
		[17] = {
			power = "Elmo Macabro",
			desc = "[Passivo] +2 Melee (Sword/Axe/Club), +5% Dano em alvo <=40% HP | [Ao abater monstro] +190 HP (Recarga: 1.5s)",
			stats = { melee = 2, executePct = 5, killHealHp = 190 }
		}
	},
	[2323] = { -- Hat of the Mad
		[11] = {
			power = "Chapéu do Insano",
			desc = "[Passivo] +2 ML, +3% Chance Crítica | [Trade-off] +3% Dano Recebido",
			stats = { ml = 2, critChance = 3, berserkTakenPct = 3 }
		},
		[12] = {
			power = "Loucura Arcana",
			desc = "[Passivo] +2 ML | [Mana >=70%] +7% Dano | [Trade-off] +3% Dano Recebido",
			stats = { ml = 2, highManaDmgPct = 7, berserkTakenPct = 3 }
		}
	},
	[12630] = { -- Cobra Crown
		[11] = {
			power = "Coroa da Serpente",
			desc = "[Passivo] +2 ML, +8% Dano em alvo com DoT | [Ao acertar Fogo/Físico: 12% chance] Queimadura de 60/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { ml = 2, dotAmpPct = 8, burnChance = 12, burnDmg = 60 }
		},
		[13] = {
			power = "Coroa Venenosa",
			desc = "[Passivo] +2 ML, +5% Dano Terra | [Ao acertar Terra/Físico: 15% chance] Veneno de 65/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { ml = 2, earthPct = 5, poisonChance = 15, poisonDmg = 65 }
		}
	},
	[18398] = { -- Gill Gugel
		[13] = {
			power = "Capuz das Brânquias",
			desc = "[Passivo] +2 ML, +6% Eficácia de Curas, +5% Dano Terra",
			stats = { ml = 2, healAmpPct = 6, earthPct = 5 }
		},
		[14] = {
			power = "Elmo Submarino",
			desc = "[Passivo] +2 ML, +5% Dano Gelo | [Sob Utamo Vita] -6% Dano Recebido",
			stats = { ml = 2, icePct = 5, manaShieldEffPct = 6 }
		}
	},
	[26130] = { -- Tiara of Power
		[11] = {
			power = "Tiara Voltaica",
			desc = "[Passivo] +2 ML, +15 Velocidade, +6% Dano Energia",
			stats = { ml = 2, speed = 15, energyPct = 6 }
		},
		[14] = {
			power = "Tiara Cinética",
			desc = "[Passivo] +2 ML, +18 Velocidade, +4% Dano Gelo, +3% Esquiva (Recarga global 1.2s)",
			stats = { ml = 2, speed = 18, icePct = 4, dodgePct = 3 }
		}
	},
	[7900] = { -- Magma Monocle
		[11] = {
			power = "Monóculo Magmático",
			desc = "[Passivo] +1 ML, +5% Dano Fogo, +7% Res. Fogo | [Ao acertar Fogo/Físico: 12% chance] Queimadura de 60/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { ml = 1, firePct = 5, fireResPct = 7, burnChance = 12, burnDmg = 60 }
		}
	},
	[7901] = { -- Lightning Headband
		[11] = {
			power = "Bandana Voltaica",
			desc = "[Passivo] +1 ML, +6% Dano Energia, +7% Res. Energia | [Ao acertar Energia/Físico: 12% chance] Raio em até 2 monstros (2 SQMs) por 65 Energia (Recarga: 1.6s)",
			stats = { ml = 1, energyPct = 6, energyResPct = 7, chainShockChance = 12, chainShockDmg = 65 }
		},
		[12] = {
			power = "Tiara da Tormenta",
			desc = "[Passivo] +1 ML, +5% Dano Energia, 2% do dano Death/Energia em Mana (50% PvP), +6% Res. Energia",
			stats = { ml = 1, siphonManaPct = 2, energyPct = 5, energyResPct = 6 }
		}
	},
	[7902] = { -- Glacier Mask
		[14] = {
			power = "Máscara Glacial",
			desc = "[Passivo] +1 ML, +6% Dano Gelo, +7% Res. Gelo | [Ao acertar Gelo/Físico: 14% chance] Slow de -28% por 2.6s (Recarga: 1.8s)",
			stats = { ml = 1, icePct = 6, iceResPct = 7, frostSlowChance = 14, frostSlowPct = 28 }
		}
	},
	[7903] = { -- Terra Hood
		[13] = {
			power = "Capuz Telúrico",
			desc = "[Passivo] +1 ML, +6% Dano Terra, +7% Res. Terra | [Ao acertar Terra/Físico: 14% chance] Veneno de 60/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { ml = 1, earthPct = 6, earthResPct = 7, poisonChance = 14, poisonDmg = 60 }
		}
	},
	[13756] = { -- Mage's Cap
		[11] = {
			power = "Quepe do Feiticeiro",
			desc = "[Passivo] +2 ML, +16 Mana/s, +4% Dano Fogo",
			stats = { ml = 2, manaRegen = 16, firePct = 4 }
		},
		[14] = {
			power = "Quepe Criogênico",
			desc = "[Passivo] +2 ML, +16 Mana/s, +4% Dano Gelo",
			stats = { ml = 2, manaRegen = 16, icePct = 4 }
		}
	},
	[11368] = { -- Jade Hat
		[13] = {
			power = "Chapéu de Jade",
			desc = "[Passivo] +2 ML, +10% Cura/Mana de Poções, +7% Eficácia de Curas",
			stats = { ml = 2, potionAmpPct = 10, healAmpPct = 7 }
		},
		[14] = {
			power = "Chapéu Esmeralda",
			desc = "[Passivo] +1 ML, +15 Velocidade, +4% Dano Gelo | [Mana >=70%] +6% Dano",
			stats = { ml = 1, speed = 15, icePct = 4, highManaDmgPct = 6 }
		}
	},
	[10016] = { -- Batwing Hat
		[12] = {
			power = "Asa Noturna",
			desc = "[Passivo] +1 ML, +14 Velocidade, +5% Dano Death, +3% Esquiva (Recarga global 1.2s)",
			stats = { ml = 1, speed = 14, deathPct = 5, dodgePct = 3 }
		},
		[13] = {
			power = "Capuz Crepuscular",
			desc = "[Passivo] +1 ML, +14 Mana/s, +4% Esquiva (Recarga global 1.2s)",
			stats = { ml = 1, manaRegen = 14, dodgePct = 4 }
		}
	},
	[10570] = { -- Witch Hat
		[11] = {
			power = "Chapéu da Bruxa",
			desc = "[Passivo] +1 ML, +10% Cura/Mana de Poções, +7% Dano em alvo com DoT",
			stats = { ml = 1, potionAmpPct = 10, dotAmpPct = 7 }
		},
		[12] = {
			power = "Chapéu do Feitiço",
			desc = "[Passivo] +1 ML | [Sob Utamo Vita] -6% Dano Recebido | [Ao acertar Death/Energia/Físico: 14% chance] Maldição de 65/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { ml = 1, manaShieldEffPct = 6, curseChance = 14, curseDmg = 65 }
		}
	},
	[25413] = { -- Shroud of Despair
		[12] = {
			power = "Mortalha do Desespero",
			desc = "[Passivo] +2 ML, +6% Dano Death, +5% Dano em alvo <=40% HP, +6% Res. Death",
			stats = { ml = 2, deathPct = 6, executePct = 5, deathResPct = 6 }
		}
	},
	[24744] = { -- Enchanted Werewolf Helmet
		[15] = {
			power = "Elmo Licantropo",
			desc = "[Passivo] +2 Distance, +18 Velocidade | [Ao acertar Físico: 12% chance] Sangramento de 65/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { distance = 2, speed = 18, bleedChance = 12, bleedDmg = 65 }
		},
		[16] = {
			power = "Fúria Lupina",
			desc = "[Passivo] +2 Distance, +180 Max HP | [Alvo <=1 SQM] +6% Dano",
			stats = { distance = 2, maxHp = 180, closeRangePct = 6 }
		}
	},
	[2664] = { -- Wood Cape
		[15] = {
			power = "Capa Silvestre",
			desc = "[Passivo] +2 Distance, +6% Res. Terra | [Alvo >=4 SQMs] +7% Dano",
			stats = { distance = 2, sniperPct = 7, earthResPct = 6 }
		},
		[16] = {
			power = "Manto de Madeira",
			desc = "[Passivo] +1 Distance, +4% Esquiva (Recarga global 1.2s), +5% Res. Física",
			stats = { distance = 1, dodgePct = 4, physResPct = 5 }
		}
	},
	[2475] = { -- Warrior Helmet
		[17] = {
			power = "Elmo do Guerreiro",
			desc = "[Passivo] +2 Melee (Sword/Axe/Club), +3% Chance Crítica | [Alvo <=1 SQM] +5% Dano",
			stats = { melee = 2, critChance = 3, closeRangePct = 5 }
		}
	},
	[2497] = { -- Crusader Helmet
		[18] = {
			power = "Voto do Cruzado",
			desc = "[Passivo] +2 Shielding, +5% Dano Holy, 4% Reflexão Holy em Melee <=2 SQMs (teto 15% HP; 50% PvP)",
			stats = { shielding = 2, holyPct = 5, reflectPct = 4 }
		}
	},
	[2502] = { -- Dwarven Helmet
		[16] = {
			power = "Elmo Anão",
			desc = "[Passivo] -3% Dano Recebido, +6% Res. Física | [HP <=45%] -6% Dano Recebido",
			stats = { reductionPct = 3, lowHpDefPct = 6, physResPct = 6 }
		}
	},
	[24261] = { -- Crest of the Deep Seas
		[14] = {
			power = "Crista dos Mares",
			desc = "[Passivo] +1 ML, +15 Velocidade, +5% Dano Gelo",
			stats = { ml = 1, speed = 15, icePct = 5 }
		},
		[16] = {
			power = "Crista Abissal",
			desc = "[Passivo] +2 Distance, +160 Max HP, +7% Res. Gelo",
			stats = { distance = 2, maxHp = 160, iceResPct = 7 }
		}
	},
	[3972] = { -- Bonelord Helmet
		[11] = {
			power = "Elmo Ocular",
			desc = "[Passivo] +1 ML, +5% Dano Energia | [Alvo >=4 SQMs] +6% Dano",
			stats = { ml = 1, energyPct = 5, sniperPct = 6 }
		},
		[12] = {
			power = "Visão do Observador",
			desc = "[Passivo] +1 ML, +16 Mana/s, 2% do dano Death/Energia em Mana (50% PvP)",
			stats = { ml = 1, manaRegen = 16, siphonManaPct = 2 }
		}
	},
	[24848] = { -- Shamanic Mask
		[13] = {
			power = "Máscara Tribal",
			desc = "[Passivo] +2 ML, +7% Eficácia de Curas, +4% Dano Terra",
			stats = { ml = 2, healAmpPct = 7, earthPct = 4 }
		}
	},
	[6096] = { -- Pirate Hat
		[12] = {
			power = "Tricórnio Sombrio",
			desc = "[Passivo] +1 ML, +16 Velocidade, +3% Esquiva (Recarga global 1.2s) | [Ao abater monstro] +110 Mana (Recarga: 1.5s)",
			stats = { ml = 1, speed = 16, dodgePct = 3, killHealMana = 110 }
		},
		[17] = {
			power = "Chapéu do Saqueador",
			desc = "[Passivo] +2 Melee (Sword/Axe/Club) | [Ao abater monstro] +160 HP, +20 Velocidade (3s) (Recarga: 1.5s)",
			stats = { melee = 2, killHealHp = 160, killHasteSpeed = 20 }
		}
	},
	[2462] = { -- Devil Helmet
		[11] = {
			power = "Elmo Diabólico",
			desc = "[Passivo] +1 ML, +5% Dano Fogo, +7% Res. Fogo",
			stats = { ml = 1, firePct = 5, fireResPct = 7 }
		}
	},
	[7458] = { -- Fur Cap
		[14] = {
			power = "Gorro Ártico",
			desc = "[Passivo] +1 ML, +5% Dano Gelo, +8% Res. Gelo",
			stats = { ml = 1, icePct = 5, iceResPct = 8 }
		}
	},
	-- === ARMADURAS ===
	[12643] = { -- Royal Scale Robe
		[11] = {
			power = "Manto das Brasas",
			desc = "[Passivo] +2 ML, +5% Dano Fogo, +5% Res. Fogo | [Ao acertar Fogo/Físico: 12% chance] Queimadura de 65/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { ml = 2, firePct = 5, fireResPct = 5, burnChance = 12, burnDmg = 65 }
		},
		[14] = {
			power = "Escamas Gélidas",
			desc = "[Passivo] +2 ML, +5% Dano Gelo | [Ao acertar: 22% chance] Eco após 160ms de 35% do golpe em Gelo (máx. 420; 50% PvP; Recarga: 2.4s)",
			stats = { ml = 2, icePct = 5 },
			mechanics = {
				{ kind = "echo_strike", id = "i12643_v14_echo", chance = 22, pctOfHit = 0.35, maxDmg = 420, delayMs = 160, icdMs = 2400, dmgType = COMBAT_ICEDAMAGE, effect = CONST_ME_ICEATTACK, distEffect = CONST_ANI_SMALLICE }
			}
		}
	},
	[9776] = { -- Yalahari Armor
		[17] = {
			power = "Couraça Sanguinária",
			desc = "[Passivo] +2 Melee (Sword/Axe/Club), +5% Dano em alvo <=40% HP, +6% Res. Death",
			stats = { melee = 2, executePct = 5, deathResPct = 6 }
		},
		[18] = {
			power = "Couraça de Yalahar",
			desc = "[Passivo] +2 Shielding, +220 Max HP, +7% Res. Death | [Ao sofrer golpe >=4% Max HP] Barreira de 7% Max HP (teto 15% HP/750, dura 4.5s; Recarga: 8s)",
			stats = { shielding = 2, maxHp = 220, deathResPct = 7 },
			mechanics = {
				{ kind = "barrier", id = "i9776_v18_bar", trigger = "on_hurt", durationMs = 4500, minHitPct = 4, pctMaxHp = 7, icdMs = 8000, effect = CONST_ME_HOLYDAMAGE }
			}
		}
	},
	[18399] = { -- Gill Coat
		[13] = {
			power = "Manto das Brânquias",
			desc = "[Passivo] +2 ML, +6% Eficácia de Curas, +5% Dano Terra, +7% Dano em alvo com DoT",
			stats = { ml = 2, healAmpPct = 6, earthPct = 5, dotAmpPct = 7 }
		},
		[14] = {
			power = "Túnica Submarina",
			desc = "[Passivo] +2 ML, +5% Dano Gelo | [Sob Utamo Vita] -7% Dano Recebido",
			stats = { ml = 2, icePct = 5, manaShieldEffPct = 7 }
		}
	},
	[8888] = { -- Master Archer's Armor
		[15] = {
			power = "Couraça da Luz",
			desc = "[Passivo] +2 Distance, +4% Dano extra Holy em golpe Físico puro (50% PvP) | [Alvo >=4 SQMs] +6% Dano",
			stats = { distance = 2, holyProcPct = 4, sniperPct = 6 }
		},
		[16] = {
			power = "Couraça do Arqueiro Real",
			desc = "[Passivo] +2 Distance, +160 Max HP, +4% Esquiva (Recarga global 1.2s) | [Ao esquivar] contra-ataque Holy (85 + 1x Distance <=6 SQMs; 50% PvP) (Recarga: 2s)",
			stats = { distance = 2, maxHp = 160, dodgePct = 4 },
			mechanics = {
				{ kind = "dodge_react", id = "i8888_v16_ddg", counterDmg = 85, scaleStat = "distance", scaleMult = 1, icdMs = 2000, dmgType = COMBAT_HOLYDAMAGE, effect = CONST_ME_HOLYDAMAGE, distEffect = CONST_ANI_HOLY }
			}
		}
	},
	[15407] = { -- Depth Lorica
		[16] = {
			power = "Escama Abissal",
			desc = "[Passivo] +2 Distance, +180 Max HP, -3% Dano Recebido, +7% Res. Death",
			stats = { distance = 2, maxHp = 180, reductionPct = 3, deathResPct = 7 }
		}
	},
	[12642] = { -- Royal Draken Mail
		[17] = {
			power = "Escama do Dragão",
			desc = "[Passivo] +2 Melee (Sword/Axe/Club), +220 Max HP, +3% Life Leech | [Alvo <=1 SQM] +5% Dano",
			stats = { melee = 2, maxHp = 220, lifeLeech = 3, closeRangePct = 5 }
		}
	},
	[15406] = { -- Ornate Chestplate
		[18] = {
			power = "Peitoral Inabalável",
			desc = "[Passivo] +300 Max HP, -4% Dano Recebido | [Ao sofrer golpe >=12% Max HP deixando HP <=26%] -35% Dano do golpe, limpa Sangramento/Slow e Barreira de 12% Max HP (máx. 750, dura 4.5s; Recarga: 50s)",
			stats = { maxHp = 300, reductionPct = 4 },
			mechanics = {
				{ kind = "last_stand", id = "i15406_v18_ls", thresholdPct = 26, hitMitigatePct = 35, cleanse = true, barrierPct = 12, icdMs = 50000, effect = CONST_ME_HOLYAREA }
			}
		}
	},
	[32419] = { -- Falcon Plate
		[17] = {
			power = "Placa Carmesim",
			desc = "[Passivo] +2 Melee (Sword/Axe/Club), +280 Max HP | [Ao sofrer golpe >=4% Max HP] Barreira de 8% Max HP (teto 15% HP/750, dura 4.5s; Recarga: 8s)",
			stats = { melee = 2, maxHp = 280 },
			mechanics = {
				{ kind = "barrier", id = "i32419_v17_bar", trigger = "on_hurt", durationMs = 4500, minHitPct = 4, pctMaxHp = 8, icdMs = 8000, effect = CONST_ME_DRAWBLOOD }
			}
		},
		[18] = {
			power = "Placa Soberana",
			desc = "[Passivo] +320 Max HP, -5% Dano Recebido, 4% Reflexão Holy em Melee <=2 SQMs (teto 15% HP; 50% PvP) | [Melee <=1 SQM] -5% Dano Recebido",
			stats = { maxHp = 320, reductionPct = 5, boxDefPct = 5, reflectPct = 4 }
		}
	},
	[30883] = { -- Gnome Armor
		[15] = {
			power = "Cota Faraday",
			desc = "[Passivo] +2 Distance, +4% Esquiva (Recarga global 1.2s) | [Ao esquivar] +28 Velocidade (2.5s), +3% Max Mana (Recarga: 2s)",
			stats = { distance = 2, dodgePct = 4 },
			mechanics = {
				{ kind = "dodge_react", id = "i30883_v15_ddg", manaGainPct = 3, hasteSpeed = 28, hasteMs = 2500, icdMs = 2000 }
			}
		},
		[16] = {
			power = "Núcleo Prismático",
			desc = "[Passivo] +240 Max HP, -4% Dano Recebido | [Ao sofrer golpe Físico <=2 SQMs] Contra-golpe Energia (60 + 2x Shielding; 50% PvP; Recarga: 2.2s)",
			stats = { maxHp = 240, reductionPct = 4 },
			mechanics = {
				{ kind = "shield_counter", id = "i30883_v16_cnt", baseDmg = 60, scaleStat = "shielding", scaleMult = 2, icdMs = 2200, dmgType = COMBAT_ENERGYDAMAGE, effect = CONST_ME_ENERGYHIT }
			}
		}
	},
	[25190] = { -- Firemind Raiment
		[11] = {
			power = "Núcleo Magmático",
			desc = "[Passivo] +2 ML, +6% Dano Fogo | [Ao acertar alvo sob Queimadura] Dano extra Fogo (24% do golpe + 50, máx. 400; 50% PvP; Recarga: 1.8s)",
			stats = { ml = 2, firePct = 6 },
			mechanics = {
				{ kind = "cond_exploit", id = "i25190_v11_exp", requires = "fire", pctOfHit = 0.24, baseBonus = 50, maxDmg = 400, icdMs = 1800, dmgType = COMBAT_FIREDAMAGE, effect = CONST_ME_HITBYFIRE }
			}
		}
	},
	[25191] = { -- Earthmind Raiment
		[13] = {
			power = "Manto Terramântico",
			desc = "[Passivo] +2 ML, +6% Dano Terra | [Ao acertar] +1 carga (máx. 4, dura 6.5s, mín. 0.8s/carga); na 4ª cura aliado ferido em 4 SQMs (120 + 1.5x ML; 70% solo) (Recarga: 5s)",
			stats = { ml = 2, earthPct = 6 },
			mechanics = {
				{ kind = "charge", id = "i25191_v13_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 5000, climaxType = "heal_pulse", baseDmg = 120, scaleStat = "ml", scaleMult = 1.5, effect = CONST_ME_MAGIC_GREEN }
			}
		}
	},
	[25192] = { -- Thundermind Raiment
		[12] = {
			power = "Manto da Tormenta",
			desc = "[Passivo] +2 ML, +6% Dano Energia | [Ao acertar Energia/Físico: 10% chance] Raio em até 2 monstros (2 SQMs) por 60 Energia (Recarga: 1.6s) | [Ao acertar: 20% chance] Eco após 160ms de 38% do golpe em Energia (máx. 430; 50% PvP; Recarga: 2.4s)",
			stats = { ml = 2, energyPct = 6, chainShockChance = 10, chainShockDmg = 60 },
			mechanics = {
				{ kind = "echo_strike", id = "i25192_v12_echo", chance = 20, pctOfHit = 0.38, maxDmg = 430, delayMs = 160, icdMs = 2400, dmgType = COMBAT_ENERGYDAMAGE, effect = CONST_ME_ENERGYHIT }
			}
		}
	},
	[25193] = { -- Frostmind Raiment
		[14] = {
			power = "Manto Permafrost",
			desc = "[Passivo] +2 ML, +6% Dano Gelo, +10% Dano em alvo com Slow | [Ao acertar Gelo/Físico: 14% chance] Slow de -30% por 2.6s (Recarga: 1.8s)",
			stats = { ml = 2, icePct = 6, ccAmpPct = 10, frostSlowChance = 14, frostSlowPct = 30 }
		}
	},
	[25186] = { -- Firesoul Tabard
		[15] = {
			power = "Tabardo Ígneo",
			desc = "[Passivo] +2 Distance, +5% Dano Fogo | [Ao acertar Fogo/Físico: 12% chance] Queimadura de 60/s por 3s (50% PvP; Recarga: 1.6s) | [Ao acertar Físico sem dano secundário] +14% do golpe em dano extra Fogo (máx. 250; 50% PvP)",
			stats = { distance = 2, firePct = 5, burnChance = 12, burnDmg = 60 },
			mechanics = {
				{ kind = "hybrid_split", id = "i25186_v15_hyb", pct = 0.14, maxDmg = 250, fromType = COMBAT_PHYSICALDAMAGE, toType = COMBAT_FIREDAMAGE }
			}
		}
	},
	[25187] = { -- Earthsoul Tabard
		[16] = {
			power = "Tabardo do Bastião",
			desc = "[Passivo] +2 Distance, -3% Dano Recebido, +7% Res. Terra | [HP <=45%] -8% Dano Recebido",
			stats = { distance = 2, reductionPct = 3, lowHpDefPct = 8, earthResPct = 7 }
		}
	},
	[25174] = { -- Fireheart Cuirass
		[17] = {
			power = "Couraça Fornalha",
			desc = "[Passivo] +2 Melee (Sword/Axe/Club), +5% Dano Fogo | [Ao acertar Fogo/Físico: 14% chance] Queimadura de 65/s por 3s (50% PvP; Recarga: 1.6s) | [Ao acertar Físico sem dano secundário] +14% do golpe em dano extra Fogo (máx. 260; 50% PvP)",
			stats = { melee = 2, firePct = 5, burnChance = 14, burnDmg = 65 },
			mechanics = {
				{ kind = "hybrid_split", id = "i25174_v17_hyb", pct = 0.14, maxDmg = 260, fromType = COMBAT_PHYSICALDAMAGE, toType = COMBAT_FIREDAMAGE }
			}
		}
	},
	[25180] = { -- Thunderheart Cuirass
		[17] = {
			power = "Couraça Voltaica",
			desc = "[Passivo] +2 Melee (Sword/Axe/Club), +3% Chance Crítica, +6% Res. Energia | [Ao acertar Energia/Físico: 12% chance] Raio em até 2 monstros (2 SQMs) por 70 Energia (Recarga: 1.6s)",
			stats = { melee = 2, critChance = 3, energyResPct = 6, chainShockChance = 12, chainShockDmg = 70 }
		}
	},
	[25183] = { -- Frostheart Cuirass
		[18] = {
			power = "Couraça Glacial",
			desc = "[Passivo] +2 Shielding, -4% Dano Recebido | [Ao acertar Gelo/Físico: 16% chance] Slow de -28% por 2.6s (Recarga: 1.8s) | [Ao sofrer golpe Físico <=2 SQMs] Contra-golpe Gelo (55 + 2x Shielding; aplica -25% Slow (2.2s); 50% PvP; Recarga: 2.4s)",
			stats = { shielding = 2, reductionPct = 4, frostSlowChance = 16, frostSlowPct = 28 },
			mechanics = {
				{ kind = "shield_counter", id = "i25183_v18_cnt", baseDmg = 55, scaleStat = "shielding", scaleMult = 2, applySlow = true, icdMs = 2400, dmgType = COMBAT_ICEDAMAGE, effect = CONST_ME_ICETORNADO }
			}
		}
	},
	[18404] = { -- Prismatic Armor
		[16] = {
			power = "Malha Prismática",
			desc = "[Passivo] +200 Max HP, -4% Dano Recebido, +4% Esquiva (Recarga global 1.2s) | [Ao esquivar] Barreira de 6% Max HP (teto 15% HP/750, dura 4s; Recarga: 7s)",
			stats = { maxHp = 200, reductionPct = 4, dodgePct = 4 },
			mechanics = {
				{ kind = "barrier", id = "i18404_v16_bar", trigger = "on_dodge", durationMs = 4000, pctMaxHp = 6, icdMs = 7000, effect = CONST_ME_MAGIC_BLUE }
			}
		}
	},
	[2472] = { -- Magic Plate Armor
		[17] = {
			power = "Placa Sanguínea",
			desc = "[Passivo] +2 Melee (Sword/Axe/Club), +220 Max HP, +3% Life Leech | [Ao abater monstro] +100 HP (Recarga: 1.5s)",
			stats = { melee = 2, maxHp = 220, lifeLeech = 3, killHealHp = 100 }
		},
		[18] = {
			power = "Armadura Rúnica",
			desc = "[Passivo] +250 Max HP, -5% Dano Recebido | [Ao sofrer golpe >=4% Max HP] Barreira de 7% Max HP (teto 15% HP/750, dura 4.5s; Recarga: 9s)",
			stats = { maxHp = 250, reductionPct = 5 },
			mechanics = {
				{ kind = "barrier", id = "i2472_v18_bar", trigger = "on_hurt", durationMs = 4500, minHitPct = 4, pctMaxHp = 7, icdMs = 9000, effect = CONST_ME_HOLYDAMAGE }
			}
		}
	},
	[2503] = { -- Dwarven Armor
		[16] = {
			power = "Cota Anã",
			desc = "[Passivo] +180 Max HP, -4% Dano Recebido, +7% Res. Física | [HP <=45%] -6% Dano Recebido",
			stats = { maxHp = 180, reductionPct = 4, lowHpDefPct = 6, physResPct = 7 }
		},
		[17] = {
			power = "Aço da Montanha",
			desc = "[Passivo] +160 Max HP, -3% Dano Recebido, +6% Res. Física | [Alvo <=1 SQM] +5% Dano",
			stats = { maxHp = 160, reductionPct = 3, closeRangePct = 5, physResPct = 6 }
		}
	},
	[15489] = { -- Calopteryx Cape
		[12] = {
			power = "Asas do Vazio",
			desc = "[Passivo] +1 ML, +15 Velocidade, +3% Esquiva (Recarga global 1.2s) | [Sob Utamo Vita] -6% Dano Recebido",
			stats = { ml = 1, speed = 15, manaShieldEffPct = 6, dodgePct = 3 }
		},
		[13] = {
			power = "Casulo Quitinado",
			desc = "[Passivo] +1 ML, +5% Eficácia de Curas, +5% Dano Terra, +7% Res. Gelo",
			stats = { ml = 1, healAmpPct = 5, earthPct = 5, iceResPct = 7 }
		},
		[14] = {
			power = "Manto Quitinado",
			desc = "[Passivo] +1 ML, +15 Velocidade, +5% Dano Gelo | [Ao acertar Gelo/Físico: 18% chance] Slow de -28% por 2.6s (Recarga: 1.8s)",
			stats = { ml = 1, speed = 15, icePct = 5, frostSlowChance = 18, frostSlowPct = 28 }
		}
	},
	[2494] = { -- Demon Armor
		[11] = {
			power = "Manto Demoníaco",
			desc = "[Passivo] +2 ML, +5% Dano Fogo, +8% Res. Fogo | [HP <=50%] +6% Dano",
			stats = { ml = 2, firePct = 5, lowHpOffPct = 6, fireResPct = 8 }
		}
	},
	[2492] = { -- Dragon Scale Mail
		[17] = {
			power = "Armadura Escamada",
			desc = "[Passivo] +2 Melee (Sword/Axe/Club), +200 Max HP, +7% Res. Fogo | [Ao acertar Fogo/Físico: 12% chance] Queimadura de 65/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { melee = 2, maxHp = 200, fireResPct = 7, burnChance = 12, burnDmg = 65 }
		}
	},
	[2466] = { -- Golden Armor
		[15] = {
			power = "Armadura Solar",
			desc = "[Passivo] +2 Distance, +5% Dano Holy, +4% Dano extra Holy em golpe Físico puro (50% PvP)",
			stats = { distance = 2, holyPct = 5, holyProcPct = 4 }
		},
		[18] = {
			power = "Couraça Dourada",
			desc = "[Passivo] +2 Shielding, +220 Max HP, +7% Res. Holy",
			stats = { shielding = 2, maxHp = 220, holyResPct = 7 }
		}
	},
	[2487] = { -- Crown Armor
		[18] = {
			power = "Couraça Real",
			desc = "[Passivo] +2 Shielding, +5% Eficácia de Curas | [Melee <=1 SQM] -5% Dano Recebido",
			stats = { shielding = 2, healAmpPct = 5, boxDefPct = 5 }
		}
	},
	[2476] = { -- Knight Armor
		[17] = {
			power = "Peitoral de Aço",
			desc = "[Passivo] +2 Melee (Sword/Axe/Club), +5% Res. Física | [Alvo <=1 SQM] +5% Dano",
			stats = { melee = 2, closeRangePct = 5, physResPct = 5 }
		}
	},
	[2505] = { -- Elven Mail
		[13] = {
			power = "Malha Élfica",
			desc = "[Passivo] +1 ML, +6% Eficácia de Curas, +3% Esquiva (Recarga global 1.2s), +6% Res. Terra",
			stats = { ml = 1, healAmpPct = 6, dodgePct = 3, earthResPct = 6 }
		},
		[14] = {
			power = "Cota Silvestre",
			desc = "[Passivo] +1 ML, +14 Velocidade, +4% Esquiva (Recarga global 1.2s), +6% Res. Gelo",
			stats = { ml = 1, speed = 14, dodgePct = 4, iceResPct = 6 }
		}
	},
	[8819] = { -- Magician's Robe
		[11] = {
			power = "Túnica do Mago",
			desc = "[Passivo] +2 ML, +15 Mana/s, +4% Dano Fogo",
			stats = { ml = 2, manaRegen = 15, firePct = 4 }
		},
		[12] = {
			power = "Manto da Guilda Arcana",
			desc = "[Passivo] +2 ML, +15 Mana/s, +4% Dano Energia",
			stats = { ml = 2, manaRegen = 15, energyPct = 4 }
		}
	},
	[8821] = { -- Witchhunter's Coat
		[12] = {
			power = "Sobretudo Caçador",
			desc = "[Passivo] +2 ML, +5% Dano Death, +6% Res. Death",
			stats = { ml = 2, deathPct = 5, deathResPct = 6 }
		},
		[13] = {
			power = "Casaco Purificador",
			desc = "[Passivo] +2 ML, +6% Eficácia de Curas, +6% Res. Death",
			stats = { ml = 2, healAmpPct = 6, deathResPct = 6 }
		}
	},
	[2655] = { -- Red Robe
		[11] = {
			power = "Manto Rubro",
			desc = "[Passivo] +1 ML, +7% Dano Crítico, +5% Dano Fogo",
			stats = { ml = 1, critDamage = 7, firePct = 5 }
		},
		[12] = {
			power = "Veste Escarlate",
			desc = "[Passivo] +1 ML, +3% Life Leech, +4% Dano Death",
			stats = { ml = 1, lifeLeech = 3, deathPct = 4 }
		}
	},
	[2500] = { -- Amazon Armor
		[15] = {
			power = "Couraça Amazônica",
			desc = "[Passivo] +2 Distance, +15 Velocidade, +3% Chance Crítica",
			stats = { distance = 2, speed = 15, critChance = 3 }
		},
		[16] = {
			power = "Placa das Amazonas",
			desc = "[Passivo] +2 Distance, +4% Esquiva (Recarga global 1.2s) | [HP <=45%] -6% Dano Recebido",
			stats = { distance = 2, lowHpDefPct = 6, dodgePct = 4 }
		}
	},
	[8891] = { -- Paladin Armor
		[15] = {
			power = "Túnica do Paladino",
			desc = "[Passivo] +2 Distance, +14 Mana/s, +4% Dano extra Holy em golpe Físico puro (50% PvP)",
			stats = { distance = 2, manaRegen = 14, holyProcPct = 4 }
		},
		[16] = {
			power = "Malha do Paladino",
			desc = "[Passivo] +2 Distance, +170 Max HP, -3% Dano Recebido",
			stats = { distance = 2, maxHp = 170, reductionPct = 3 }
		}
	},
	[11301] = { -- Zaoan Armor
		[15] = {
			power = "Armadura de Zao",
			desc = "[Passivo] +2 Distance, +15 Velocidade, +6% Res. Física",
			stats = { distance = 2, speed = 15, physResPct = 6 }
		}
	},
	[12607] = { -- Elite Draken Mail
		[17] = {
			power = "Cota Draken",
			desc = "[Passivo] +2 Melee (Sword/Axe/Club), +15 Velocidade | [Ao abater monstro] +22 Velocidade (3s) (Recarga: 1.5s)",
			stats = { melee = 2, speed = 15, killHasteSpeed = 22 }
		}
	},
	[8865] = { -- Dark Lord's Cape
		[11] = {
			power = "Manto do Lorde Sombrio",
			desc = "[Passivo] +2 ML, +7% Dano em alvo com DoT, +7% Res. Death",
			stats = { ml = 2, dotAmpPct = 7, deathResPct = 7 }
		},
		[12] = {
			power = "Capa do Lorde Sombrio",
			desc = "[Passivo] +2 ML, +6% Dano Death | [Ao acertar Death/Energia/Físico: 14% chance] Maldição de 65/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { ml = 2, deathPct = 6, curseChance = 14, curseDmg = 65 }
		}
	},
	[8866] = { -- Robe of the Ice Queen
		[13] = {
			power = "Manto da Rainha",
			desc = "[Passivo] +2 ML, +6% Eficácia de Curas, +8% Res. Gelo",
			stats = { ml = 2, healAmpPct = 6, iceResPct = 8 }
		},
		[14] = {
			power = "Vestes da Rainha Gélida",
			desc = "[Passivo] +2 ML, +6% Dano Gelo, +7% Res. Gelo | [Ao acertar Gelo/Físico: 14% chance] Slow de -28% por 2.6s (Recarga: 1.8s)",
			stats = { ml = 2, icePct = 6, iceResPct = 7, frostSlowChance = 14, frostSlowPct = 28 }
		}
	},
	[8867] = { -- Dragon Robe
		[11] = {
			power = "Veste do Dragão",
			desc = "[Passivo] +2 ML, +6% Dano Fogo, +8% Res. Fogo",
			stats = { ml = 2, firePct = 6, fireResPct = 8 }
		},
		[12] = {
			power = "Manto Escamado",
			desc = "[Passivo] +2 ML, +4% Dano Fogo, +4% Dano Energia | [Mana >=70%] +6% Dano",
			stats = { ml = 2, firePct = 4, energyPct = 4, highManaDmgPct = 6 }
		}
	},
	[8868] = { -- Velvet Mantle
		[11] = {
			power = "Veludo Tempestuoso",
			desc = "[Passivo] +2 ML, +5% Dano Energia, +7% Res. Energia | [Ao acertar Energia/Físico: 12% chance] Raio em até 2 monstros (2 SQMs) por 70 Energia (Recarga: 1.6s)",
			stats = { ml = 2, energyPct = 5, energyResPct = 7, chainShockChance = 12, chainShockDmg = 70 }
		},
		[12] = {
			power = "Manto de Veludo",
			desc = "[Passivo] +2 ML, +5% Dano Energia, 2% do dano Death/Energia em Mana (50% PvP), +7% Res. Energia",
			stats = { ml = 2, siphonManaPct = 2, energyPct = 5, energyResPct = 7 }
		}
	},
	[8869] = { -- Greenwood Coat
		[13] = {
			power = "Casaco da Floresta",
			desc = "[Passivo] +2 ML, +6% Eficácia de Curas, +6% Dano Terra, +8% Res. Terra",
			stats = { ml = 2, healAmpPct = 6, earthPct = 6, earthResPct = 8 }
		},
		[14] = {
			power = "Manto Verdejante",
			desc = "[Passivo] +2 ML, +16 Velocidade, +8% Res. Terra",
			stats = { ml = 2, speed = 16, earthResPct = 8 }
		}
	},
	[8890] = { -- Robe of the Underworld
		[11] = {
			power = "Manto do Submundo",
			desc = "[Passivo] +2 ML, +7% Dano em alvo com DoT, +8% Res. Death",
			stats = { ml = 2, dotAmpPct = 7, deathResPct = 8 }
		},
		[12] = {
			power = "Manto Infernal do Vazio",
			desc = "[Passivo] +2 ML, +6% Dano Death, +5% Dano em alvo <=40% HP, +8% Res. Death",
			stats = { ml = 2, deathPct = 6, executePct = 5, deathResPct = 8 }
		}
	},
	[8870] = { -- Spirit Cloak
		[11] = {
			power = "Manto Espiritual",
			desc = "[Passivo] +1 ML, +16 Mana/s | [Sob Utamo Vita] -6% Dano Recebido",
			stats = { ml = 1, manaRegen = 16, manaShieldEffPct = 6 }
		},
		[13] = {
			power = "Capa do Espírito",
			desc = "[Passivo] +1 ML, +16 Mana/s, +6% Eficácia de Curas",
			stats = { ml = 1, manaRegen = 16, healAmpPct = 6 }
		}
	},
	[8871] = { -- Focus Cape
		[11] = {
			power = "Capa do Foco",
			desc = "[Passivo] +1 ML, +3% Chance Crítica | [Mana >=70%] +7% Dano",
			stats = { ml = 1, critChance = 3, highManaDmgPct = 7 }
		},
		[14] = {
			power = "Manto Concentrado",
			desc = "[Passivo] +1 ML | [Mana >=70%] +7% Dano | [Alvo >=4 SQMs] +6% Dano",
			stats = { ml = 1, highManaDmgPct = 7, sniperPct = 6 }
		}
	},
	[8892] = { -- Ethno Coat
		[13] = {
			power = "Casaco Étnico",
			desc = "[Passivo] +1 ML, +10% Cura/Mana de Poções, +5% Dano Terra",
			stats = { ml = 1, potionAmpPct = 10, earthPct = 5 }
		},
		[14] = {
			power = "Túnica Tribal",
			desc = "[Passivo] +1 ML, +15 Velocidade, +4% Dano Gelo, +3% Esquiva (Recarga global 1.2s)",
			stats = { ml = 1, speed = 15, icePct = 4, dodgePct = 3 }
		}
	},
	[2656] = { -- Blue Robe
		[11] = {
			power = "Manto Azul Clássico",
			desc = "[Passivo] +1 ML, +200 Max Mana, +15 Mana/s",
			stats = { ml = 1, maxMana = 200, manaRegen = 15 }
		},
		[12] = {
			power = "Túnica Celeste",
			desc = "[Passivo] +1 ML | [Sob Utamo Vita] -7% Dano Recebido | [Ao atacar] Restaura +35 Mana (Recarga: 2.3s)",
			stats = { ml = 1, manaShieldEffPct = 7 },
			mechanics = {
				{ kind = "mana_refund", id = "i2656_v12_mrf", trigger = "attack", refundMana = 35, icdMs = 2300, effect = CONST_ME_MAGIC_BLUE }
			}
		}
	},
	[7884] = { -- Terra Mantle
		[13] = {
			power = "Manto de Terra",
			desc = "[Passivo] +1 ML, +5% Dano Terra, +7% Res. Terra | [Ao acertar Terra/Físico: 12% chance] Veneno de 60/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { ml = 1, earthPct = 5, earthResPct = 7, poisonChance = 12, poisonDmg = 60 }
		},
		[14] = {
			power = "Manto Telúrico",
			desc = "[Passivo] +1 ML, +8% Res. Terra | [Melee <=1 SQM] -5% Dano Recebido",
			stats = { ml = 1, boxDefPct = 5, earthResPct = 8 }
		}
	},
	[7897] = { -- Glacier Robe
		[13] = {
			power = "Manto da Geleira",
			desc = "[Passivo] +1 ML, +5% Eficácia de Curas, +8% Res. Gelo",
			stats = { ml = 1, healAmpPct = 5, iceResPct = 8 }
		},
		[14] = {
			power = "Veste Glacial",
			desc = "[Passivo] +1 ML, +5% Dano Gelo, +7% Res. Gelo | [Ao acertar Gelo/Físico: 14% chance] Slow de -28% por 2.6s (Recarga: 1.8s)",
			stats = { ml = 1, icePct = 5, iceResPct = 7, frostSlowChance = 14, frostSlowPct = 28 }
		}
	},
	[7898] = { -- Lightning Robe
		[11] = {
			power = "Veste Elétrica",
			desc = "[Passivo] +1 ML, +5% Dano Energia, +7% Res. Energia | [Ao acertar Energia/Físico: 12% chance] Raio em até 2 monstros (2 SQMs) por 65 Energia (Recarga: 1.6s)",
			stats = { ml = 1, energyPct = 5, energyResPct = 7, chainShockChance = 12, chainShockDmg = 65 }
		},
		[12] = {
			power = "Veste Relâmpago",
			desc = "[Passivo] +1 ML, +3% Mana Leech, +5% Dano Energia, +7% Res. Energia",
			stats = { ml = 1, manaLeech = 3, energyPct = 5, energyResPct = 7 }
		}
	},
	[7899] = { -- Magma Coat
		[11] = {
			power = "Casaco de Magma",
			desc = "[Passivo] +1 ML, +5% Dano Fogo, +7% Res. Fogo | [Ao acertar Fogo/Físico: 14% chance] Queimadura de 65/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { ml = 1, firePct = 5, fireResPct = 7, burnChance = 14, burnDmg = 65 }
		},
		[12] = {
			power = "Manto Vulcânico",
			desc = "[Passivo] +1 ML, +8% Res. Fogo | [HP <=45%] -6% Dano Recebido",
			stats = { ml = 1, lowHpDefPct = 6, fireResPct = 8 }
		}
	},
	[11355] = { -- Spellweaver's Robe
		[11] = {
			power = "Manto do Tecelão",
			desc = "[Passivo] +2 ML, +8% Dano Crítico, +5% Dano Energia",
			stats = { ml = 2, critDamage = 8, energyPct = 5 }
		},
		[12] = {
			power = "Veste Arcana",
			desc = "[Passivo] +2 ML, 2% do dano Death/Energia em Mana (50% PvP) | [Sob Utamo Vita] -6% Dano Recebido",
			stats = { ml = 2, siphonManaPct = 2, manaShieldEffPct = 6 }
		}
	},
	[11356] = { -- Zaoan Robe
		[11] = {
			power = "Manto de Zao",
			desc = "[Passivo] +2 ML, +14 Velocidade, +5% Dano Fogo",
			stats = { ml = 2, speed = 14, firePct = 5 }
		},
		[13] = {
			power = "Túnica Imperial",
			desc = "[Passivo] +2 ML, +14 Velocidade, +6% Eficácia de Curas",
			stats = { ml = 2, speed = 14, healAmpPct = 6 }
		}
	},
	[21725] = { -- Furious Frock
		[11] = {
			power = "Veste Furiosa",
			desc = "[Passivo] +2 ML, +5% Dano Fogo | [HP <=50%] +8% Dano | [Trade-off] +3% Dano Recebido",
			stats = { ml = 2, firePct = 5, lowHpOffPct = 8, berserkTakenPct = 3 }
		},
		[14] = {
			power = "Manto Frenético",
			desc = "[Passivo] +2 ML, +3% Chance Crítica, +5% Dano Gelo",
			stats = { ml = 2, critChance = 3, icePct = 5 }
		}
	},
	[23535] = { -- Glooth Cape
		[13] = {
			power = "Capa de Glooth",
			desc = "[Passivo] +1 ML, +5% Dano Terra | [Ao usar poção] +180 HP (Recarga: 8s)",
			stats = { ml = 1, earthPct = 5, potionExtraHp = 180 }
		},
		[14] = {
			power = "Manto Alquímico",
			desc = "[Passivo] +1 ML, +12% Cura/Mana de Poções | [Ao usar poção] +120 Mana (Recarga: 8s)",
			stats = { ml = 1, potionAmpPct = 12, potionExtraMana = 120 }
		}
	},
	[29079] = { -- Swan Feather Cloak
		[13] = {
			power = "Manto de Cisne",
			desc = "[Passivo] +1 ML, +18 Velocidade, +4% Esquiva (Recarga global 1.2s)",
			stats = { ml = 1, speed = 18, dodgePct = 4 }
		},
		[14] = {
			power = "Plumagem Serena",
			desc = "[Passivo] +1 ML, +18 Velocidade | [Alvo >=4 SQMs] +6% Dano",
			stats = { ml = 1, speed = 18, sniperPct = 6 }
		}
	},
	[8885] = { -- Divine Plate
		[15] = {
			power = "Placa Divina",
			desc = "[Passivo] +2 Distance, +5% Dano Holy, +4% Dano extra Holy em golpe Físico puro (50% PvP)",
			stats = { distance = 2, holyPct = 5, holyProcPct = 4 }
		},
		[16] = {
			power = "Couraça Consagrada",
			desc = "[Passivo] +220 Max HP, -4% Dano Recebido, +7% Res. Holy",
			stats = { maxHp = 220, reductionPct = 4, holyResPct = 7 }
		}
	},
	[8886] = { -- Molten Plate
		[16] = {
			power = "Couraça Ígnea",
			desc = "[Passivo] +200 Max HP, +8% Res. Fogo | [Melee <=1 SQM] -5% Dano Recebido",
			stats = { maxHp = 200, boxDefPct = 5, fireResPct = 8 }
		}
	},
	[8887] = { -- Frozen Plate
		[16] = {
			power = "Couraça Congelada",
			desc = "[Passivo] +200 Max HP, +8% Res. Gelo | [HP <=45%] -7% Dano Recebido",
			stats = { maxHp = 200, lowHpDefPct = 7, iceResPct = 8 }
		}
	},
	[8877] = { -- Lavos Armor
		[17] = {
			power = "Cota Vulcânica",
			desc = "[Passivo] +2 Melee (Sword/Axe/Club), +5% Dano Fogo | [Ao acertar Fogo/Físico: 14% chance] Queimadura de 65/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { melee = 2, firePct = 5, burnChance = 14, burnDmg = 65 }
		}
	},
	[8878] = { -- Crystalline Armor
		[16] = {
			power = "Armadura Cristalina",
			desc = "[Passivo] +180 Max HP, +3% Esquiva (Recarga global 1.2s), +7% Res. Gelo",
			stats = { maxHp = 180, dodgePct = 3, iceResPct = 7 }
		}
	},
	[8879] = { -- Voltage Armor
		[16] = {
			power = "Cota Elétrica",
			desc = "[Passivo] +170 Max HP, +8% Res. Energia | [Melee <=1 SQM] -4% Dano Recebido",
			stats = { maxHp = 170, boxDefPct = 4, energyResPct = 8 }
		}
	},
	[8880] = { -- Swamplair Armor
		[16] = {
			power = "Couraça Pantanosa",
			desc = "[Passivo] +180 Max HP, +6% Eficácia de Curas, +8% Res. Terra",
			stats = { maxHp = 180, healAmpPct = 6, earthResPct = 8 }
		}
	},
	[8881] = { -- Fireborn Giant Armor
		[17] = {
			power = "Gigante das Chamas",
			desc = "[Passivo] +3 Sword, +5% Dano Fogo | [Ao acertar Fogo/Físico: 14% chance] Queimadura de 70/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { sword = 3, firePct = 5, burnChance = 14, burnDmg = 70 }
		}
	},
	[8882] = { -- Earthborn Titan Armor
		[17] = {
			power = "Titã da Terra",
			desc = "[Passivo] +3 Axe, +10% Pen. Armadura, +7% Res. Terra",
			stats = { axe = 3, armorPenPct = 10, earthResPct = 7 }
		}
	},
	[8883] = { -- Windborn Colossus Armor
		[17] = {
			power = "Colosso dos Ventos",
			desc = "[Passivo] +3 Club, +7% Res. Energia | [Alvo <=1 SQM] +6% Dano",
			stats = { club = 3, closeRangePct = 6, energyResPct = 7 }
		}
	},
	[8884] = { -- Oceanborn Leviathan Armor
		[18] = {
			power = "Leviatã Oceânico",
			desc = "[Passivo] +3 Shielding, +240 Max HP, +8% Res. Gelo",
			stats = { shielding = 3, maxHp = 240, iceResPct = 8 }
		}
	},
	[8889] = { -- Skullcracker Armor
		[17] = {
			power = "Armadura Quebra-Crânios",
			desc = "[Passivo] +2 Club, +5% Dano em alvo <=40% HP, +7% Res. Death",
			stats = { club = 2, executePct = 5, deathResPct = 7 }
		}
	},
	[25175] = { -- Fireheart Hauberk
		[17] = {
			power = "Cota Fornalha",
			desc = "[Passivo] +3 Axe, +5% Dano Fogo | [Ao acertar Fogo/Físico: 14% chance] Queimadura de 70/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { axe = 3, firePct = 5, burnChance = 14, burnDmg = 70 }
		}
	},
	[25176] = { -- Fireheart Platemail
		[17] = {
			power = "Placa Fornalha",
			desc = "[Passivo] +3 Club, +5% Dano Fogo | [Ao acertar Fogo/Físico: 14% chance] Queimadura de 70/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { club = 3, firePct = 5, burnChance = 14, burnDmg = 70 }
		}
	},
	[25184] = { -- Frostheart Hauberk
		[18] = {
			power = "Cota Glacial",
			desc = "[Passivo] +2 Axe, +2 Shielding, +7% Res. Gelo | [Melee <=1 SQM] -5% Dano Recebido",
			stats = { axe = 2, shielding = 2, boxDefPct = 5, iceResPct = 7 }
		}
	},
	[25188] = { -- Thundersoul Tabard
		[15] = {
			power = "Tabardo do Trovão",
			desc = "[Passivo] +3 Distance, +5% Dano Energia | [Ao acertar Energia/Físico: 12% chance] Raio em até 2 monstros (2 SQMs) por 75 Energia (Recarga: 1.6s)",
			stats = { distance = 3, energyPct = 5, chainShockChance = 12, chainShockDmg = 75 }
		}
	},
	[25189] = { -- Frostsoul Tabard
		[16] = {
			power = "Tabardo Glacial",
			desc = "[Passivo] +2 Distance, +7% Dano em alvo com Slow, +7% Res. Gelo | [Ao acertar Gelo/Físico: 14% chance] Slow de -28% por 2.6s (Recarga: 1.8s)",
			stats = { distance = 2, ccAmpPct = 7, iceResPct = 7, frostSlowChance = 14, frostSlowPct = 28 }
		}
	},
	-- === CALCAS ===
	[9777] = { -- Yalahari Leg Piece
		[15] = {
			power = "Passo Preciso de Yalahar",
			desc = "[Passivo] +2 Distance, +15 Velocidade | [Alvo >=4 SQMs] +7% Dano",
			stats = { distance = 2, speed = 15, sniperPct = 7 }
		},
		[16] = {
			power = "Grevas Blindadas de Yalahar",
			desc = "[Passivo] +2 Distance, +7% Res. Death | [HP <=45%] -7% Dano Recebido",
			stats = { distance = 2, lowHpDefPct = 7, deathResPct = 7 }
		}
	},
	[18400] = { -- Gill Legs
		[12] = {
			power = "Passo Umbral",
			desc = "[Passivo] +1 ML | [Mana >=70%] +6% Dano | [Sob Utamo Vita] -7% Dano Recebido",
			stats = { ml = 1, manaShieldEffPct = 7, highManaDmgPct = 6 }
		},
		[13] = {
			power = "Raiz Firme",
			desc = "[Passivo] +1 ML, +5% Eficácia de Curas | [Melee <=1 SQM] -5% Dano Recebido",
			stats = { ml = 1, healAmpPct = 5, boxDefPct = 5 }
		}
	},
	[18405] = { -- Prismatic Legs
		[15] = {
			power = "Passo Preciso",
			desc = "[Passivo] +2 Distance, +4% Esquiva (Recarga global 1.2s) | [Ao esquivar] +20 Velocidade (2.5s), +3% Max HP (Recarga: 2s)",
			stats = { distance = 2, dodgePct = 4 },
			mechanics = {
				{ kind = "dodge_react", id = "i18405_v15_ddg", healGainPct = 3, hasteSpeed = 20, hasteMs = 2500, icdMs = 2000 }
			}
		},
		[16] = {
			power = "Grevas da Muralha",
			desc = "[Passivo] -3% Dano Recebido, +3% Esquiva (Recarga global 1.2s), +6% Res. Física",
			stats = { reductionPct = 3, dodgePct = 3, physResPct = 6 }
		}
	},
	[15412] = { -- Ornate Legs
		[17] = {
			power = "Postura de Carnificina",
			desc = "[Passivo] +2 Melee (Sword/Axe/Club), +5% Dano em alvo <=40% HP | [Alvo <=1 SQM] +5% Dano",
			stats = { melee = 2, executePct = 5, closeRangePct = 5 }
		},
		[18] = {
			power = "Base de Ferro",
			desc = "[Passivo] +2 Shielding, -3% Dano Recebido | [Melee <=1 SQM] -5% Dano Recebido",
			stats = { shielding = 2, reductionPct = 3, boxDefPct = 5 }
		}
	},
	[32420] = { -- Falcon Greaves
		[17] = {
			power = "Passo do Senhor",
			desc = "[Passivo] +2 Melee (Sword/Axe/Club), +4% Dano em alvo <=40% HP, +4% Esquiva (Recarga global 1.2s) | [Ao abater monstro] +25 Velocidade (3s) (Recarga: 1.5s)",
			stats = { melee = 2, executePct = 4, dodgePct = 4, killHasteSpeed = 25 }
		},
		[18] = {
			power = "Grevas da Vanguarda",
			desc = "[Passivo] +2 Shielding, -4% Dano Recebido, +7% Res. Gelo | [HP <=45%] -8% Dano Recebido",
			stats = { shielding = 2, reductionPct = 4, lowHpDefPct = 8, iceResPct = 7 }
		}
	},
	[30884] = { -- Gnome Legs
		[12] = {
			power = "Grevas do Subespaço",
			desc = "[Passivo] +1 ML, +4% Dano Energia | [Sob Utamo Vita] -7% Dano Recebido",
			stats = { ml = 1, energyPct = 4, manaShieldEffPct = 7 }
		},
		[14] = {
			power = "Grevas Criogênicas",
			desc = "[Passivo] +1 ML, +5% Dano Gelo, +4% Esquiva (Recarga global 1.2s) | [Ao esquivar] contra-ataque Gelo (85 + 1x ML <=6 SQMs; 50% PvP) (Recarga: 2s)",
			stats = { ml = 1, icePct = 5, dodgePct = 4 },
			mechanics = {
				{ kind = "dodge_react", id = "i30884_v14_ddg", counterDmg = 85, scaleStat = "ml", scaleMult = 1, icdMs = 2000, dmgType = COMBAT_ICEDAMAGE, effect = CONST_ME_ICEATTACK, distEffect = CONST_ANI_SMALLICE }
			}
		},
		[15] = {
			power = "Grevas Cinéticas",
			desc = "[Passivo] +2 Distance, +18 Velocidade, +5% Esquiva (Recarga global 1.2s) | [Cap livre >=600 oz] +2% Esquiva",
			stats = { distance = 2, speed = 18, dodgePct = 5, capSpeedThreshold = 600, capDodgeBonus = 2 }
		}
	},
	[2504] = { -- Dwarven Legs
		[16] = {
			power = "Passo de Granito",
			desc = "[Passivo] +120 Max HP, -4% Dano Recebido, +6% Res. Física",
			stats = { maxHp = 120, reductionPct = 4, physResPct = 6 }
		},
		[18] = {
			power = "Base Inabalável",
			desc = "[Passivo] +2 Shielding, -3% Dano Recebido | [Melee <=1 SQM] -6% Dano Recebido",
			stats = { shielding = 2, reductionPct = 3, boxDefPct = 6 }
		}
	},
	[11304] = { -- Zaoan Legs
		[15] = {
			power = "Passada Equilibrada",
			desc = "[Passivo] +1 Distance, +10 Velocidade, +3% Esquiva (Recarga global 1.2s), +4% Res. Física",
			stats = { distance = 1, speed = 10, dodgePct = 3, physResPct = 4 }
		},
		[17] = {
			power = "Grevas do Guerreiro",
			desc = "[Passivo] +2 Melee (Sword/Axe/Club), +4% Dano em alvo <=40% HP, +4% Res. Física",
			stats = { melee = 2, executePct = 4, physResPct = 4 }
		}
	},
	[15409] = { -- Depth Ocrea
		[11] = {
			power = "Grevas Ígneas",
			desc = "[Passivo] +1 ML, +16 Mana/s, +4% Dano Fogo | [Mana >=70%] +5% Dano",
			stats = { ml = 1, manaRegen = 16, firePct = 4, highManaDmgPct = 5 }
		},
		[12] = {
			power = "Fluxo Submarino",
			desc = "[Passivo] +1 ML, +18 Mana/s | [Sob Utamo Vita] -6% Dano Recebido | [Ao sofrer golpe sob Utamo Vita] +40 Mana (Recarga: 2.6s)",
			stats = { ml = 1, manaRegen = 18, manaShieldEffPct = 6 },
			mechanics = {
				{ kind = "mana_shield_absorb", id = "i15409_v12_msa", manaRestore = 40, icdMs = 2600, effect = CONST_ME_MAGIC_BLUE }
			}
		},
		[13] = {
			power = "Ocrea Telúrica",
			desc = "[Passivo] +1 ML, +5% Dano Terra, +7% Res. Terra",
			stats = { ml = 1, earthPct = 5, earthResPct = 7 }
		}
	},
	[15490] = { -- Grasshopper Legs
		[11] = {
			power = "Salto Flamejante",
			desc = "[Passivo] +15 Velocidade, +4% Dano Fogo, +3% Esquiva (Recarga global 1.2s)",
			stats = { speed = 15, firePct = 4, dodgePct = 3 }
		},
		[12] = {
			power = "Saltos do Vácuo",
			desc = "[Passivo] +12 Mana/s, +16 Velocidade, +3% Esquiva (Recarga global 1.2s)",
			stats = { manaRegen = 12, speed = 16, dodgePct = 3 }
		},
		[13] = {
			power = "Salto Silvestre",
			desc = "[Passivo] +1 ML, +18 Velocidade, +5% Eficácia de Curas | [Alvo >=4 SQMs] +5% Dano",
			stats = { ml = 1, speed = 18, healAmpPct = 5, sniperPct = 5 }
		},
		[15] = {
			power = "Pernas Ágeis",
			desc = "[Passivo] +20 Velocidade, +3% Esquiva (Recarga global 1.2s) | [Ao esquivar] +22 Velocidade (2.5s), +3% Max Mana (Recarga: 2.2s)",
			stats = { speed = 20, dodgePct = 3 },
			mechanics = {
				{ kind = "dodge_react", id = "i15490_v15_ddg", manaGainPct = 3, hasteSpeed = 22, hasteMs = 2500, icdMs = 2200 }
			}
		}
	},
	[2469] = { -- Dragon Scale Legs
		[14] = {
			power = "Calças Dracônicas",
			desc = "[Passivo] +1 ML, +160 Max HP, +7% Res. Fogo",
			stats = { ml = 1, maxHp = 160, fireResPct = 7 }
		}
	},
	[2495] = { -- Demon Legs
		[11] = {
			power = "Grevas Demoníacas",
			desc = "[Passivo] +1 ML, +5% Dano Fogo | [HP <=50%] +6% Dano | [Trade-off] +3% Dano Recebido",
			stats = { ml = 1, firePct = 5, lowHpOffPct = 6, berserkTakenPct = 3 }
		},
		[13] = {
			power = "Passo Sombrio Silvestre",
			desc = "[Passivo] +1 ML, +140 Max HP, +5% Dano Terra, +7% Res. Fogo",
			stats = { ml = 1, maxHp = 140, earthPct = 5, fireResPct = 7 }
		}
	},
	[2470] = { -- Golden Legs
		[18] = {
			power = "Grevas Áureas",
			desc = "[Passivo] +2 Shielding, 4% Reflexão Holy em Melee <=2 SQMs (teto 15% HP; 50% PvP), +7% Res. Holy",
			stats = { shielding = 2, reflectPct = 4, holyResPct = 7 }
		}
	},
	[2488] = { -- Crown Legs
		[16] = {
			power = "Grevas da Coroa",
			desc = "[Passivo] +2 Shielding, +10% Cura/Mana de Poções, -3% Dano Recebido",
			stats = { shielding = 2, potionAmpPct = 10, reductionPct = 3 }
		}
	},
	[2477] = { -- Knight Legs
		[17] = {
			power = "Base Marcial",
			desc = "[Passivo] +2 Melee (Sword/Axe/Club), +4% Res. Física | [Alvo <=1 SQM] +5% Dano",
			stats = { melee = 2, closeRangePct = 5, physResPct = 4 }
		}
	},
	[7730] = { -- Blue Legs
		[11] = {
			power = "Calças Celestes",
			desc = "[Passivo] +1 ML, +15 Mana/s | [Mana >=70%] +6% Dano",
			stats = { ml = 1, manaRegen = 15, highManaDmgPct = 6 }
		},
		[12] = {
			power = "Passo Celeste",
			desc = "[Passivo] +1 ML, +180 Max Mana | [Sob Utamo Vita] -6% Dano Recebido",
			stats = { ml = 1, maxMana = 180, manaShieldEffPct = 6 }
		}
	},
	[7885] = { -- Terra Legs
		[13] = {
			power = "Grevas Telúricas",
			desc = "[Passivo] +1 ML, +5% Dano Terra, +7% Res. Terra | [Ao acertar Terra/Físico: 12% chance] Veneno de 60/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { ml = 1, earthPct = 5, earthResPct = 7, poisonChance = 12, poisonDmg = 60 }
		},
		[14] = {
			power = "Raízes Protetoras",
			desc = "[Passivo] +1 ML, +7% Res. Terra | [Melee <=1 SQM] -5% Dano Recebido",
			stats = { ml = 1, boxDefPct = 5, earthResPct = 7 }
		}
	},
	[7894] = { -- Magma Legs
		[11] = {
			power = "Grevas Magmáticas",
			desc = "[Passivo] +1 ML, +5% Dano Fogo, +7% Res. Fogo | [Ao acertar Fogo/Físico: 12% chance] Queimadura de 60/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { ml = 1, firePct = 5, fireResPct = 7, burnChance = 12, burnDmg = 60 }
		},
		[12] = {
			power = "Passo Ígneo",
			desc = "[Passivo] +1 ML, +6% Dano em alvo com DoT, +7% Res. Fogo",
			stats = { ml = 1, dotAmpPct = 6, fireResPct = 7 }
		}
	},
	[7895] = { -- Lightning Legs
		[11] = {
			power = "Grevas Voltaicas",
			desc = "[Passivo] +1 ML, +5% Dano Energia, +7% Res. Energia | [Ao acertar Energia/Físico: 10% chance] Raio em até 2 monstros (2 SQMs) por 60 Energia (Recarga: 1.6s)",
			stats = { ml = 1, energyPct = 5, energyResPct = 7, chainShockChance = 10, chainShockDmg = 60 }
		},
		[12] = {
			power = "Passo da Tormenta",
			desc = "[Passivo] +1 ML, +15 Velocidade, +4% Dano Energia, +6% Res. Energia",
			stats = { ml = 1, speed = 15, energyPct = 4, energyResPct = 6 }
		}
	},
	[7896] = { -- Glacier Kilt
		[13] = {
			power = "Kilt Glacial",
			desc = "[Passivo] +1 ML, +5% Eficácia de Curas, +7% Res. Gelo",
			stats = { ml = 1, healAmpPct = 5, iceResPct = 7 }
		},
		[14] = {
			power = "Kilt do Inverno",
			desc = "[Passivo] +1 ML, +5% Dano Gelo, +7% Res. Gelo | [Ao acertar Gelo/Físico: 14% chance] Slow de -26% por 2.6s (Recarga: 1.8s)",
			stats = { ml = 1, icePct = 5, iceResPct = 7, frostSlowChance = 14, frostSlowPct = 26 }
		}
	},
	[21700] = { -- Icy Culottes
		[13] = {
			power = "Culotes Gélidos",
			desc = "[Passivo] +1 ML, +14 Mana/s, +8% Res. Gelo",
			stats = { ml = 1, manaRegen = 14, iceResPct = 8 }
		},
		[14] = {
			power = "Culotes Criogênicos",
			desc = "[Passivo] +1 ML, +5% Dano Gelo, +7% Dano em alvo com Slow, +6% Res. Gelo",
			stats = { ml = 1, icePct = 5, ccAmpPct = 7, iceResPct = 6 }
		}
	},
	[8923] = { -- Ranger Legs
		[15] = {
			power = "Calças do Rastreador",
			desc = "[Passivo] +2 Distance, +14 Velocidade | [Alvo >=4 SQMs] +6% Dano",
			stats = { distance = 2, speed = 14, sniperPct = 6 }
		},
		[16] = {
			power = "Calças de Patrulha",
			desc = "[Passivo] +2 Distance, +3% Esquiva (Recarga global 1.2s) | [HP <=45%] -6% Dano Recebido",
			stats = { distance = 2, lowHpDefPct = 6, dodgePct = 3 }
		}
	},
	[23539] = { -- Alloy Legs
		[11] = {
			power = "Grevas de Liga Leve",
			desc = "[Passivo] +1 ML, +16 Velocidade, +5% Res. Física",
			stats = { ml = 1, speed = 16, physResPct = 5 }
		},
		[16] = {
			power = "Grevas Metálicas",
			desc = "[Passivo] +160 Max HP, +14 Velocidade, +6% Res. Física",
			stats = { maxHp = 160, speed = 14, physResPct = 6 }
		}
	},
	[24743] = { -- Wereboar Loincloth
		[17] = {
			power = "Couro do Javali",
			desc = "[Passivo] +2 Melee (Sword/Axe/Club) | [HP <=50%] +6% Dano | [Ao acertar Físico: 14% chance] Sangramento de 70/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { melee = 2, lowHpOffPct = 6, bleedChance = 14, bleedDmg = 70 }
		}
	},
	[2507] = { -- Elven Legs
		[13] = {
			power = "Grevas Élficas",
			desc = "[Passivo] +1 ML, +5% Eficácia de Curas, +4% Esquiva (Recarga global 1.2s)",
			stats = { ml = 1, healAmpPct = 5, dodgePct = 4 }
		},
		[14] = {
			power = "Passo Élfico",
			desc = "[Passivo] +1 ML, +15 Velocidade, +4% Esquiva (Recarga global 1.2s)",
			stats = { ml = 1, speed = 15, dodgePct = 4 }
		}
	},
	[10300] = { -- Trousers of the Ancients
		[12] = {
			power = "Calças Ancestrais",
			desc = "[Passivo] +1 ML, +2% Mana Leech, +5% Dano Death",
			stats = { ml = 1, manaLeech = 2, deathPct = 5 }
		},
		[13] = {
			power = "Tecido Milenar",
			desc = "[Passivo] +1 ML, +1 Soul/12s fora de PZ, +6% Eficácia de Curas",
			stats = { ml = 1, soulRegen = 1, healAmpPct = 6 }
		}
	},
	[7464] = { -- Mammoth Fur Shorts
		[14] = {
			power = "Pele de Mamute",
			desc = "[Passivo] +1 ML, +150 Max HP, +8% Res. Gelo",
			stats = { ml = 1, maxHp = 150, iceResPct = 8 }
		},
		[16] = {
			power = "Short Ártico",
			desc = "[Passivo] +180 Max HP, +7% Res. Gelo | [Melee <=1 SQM] -5% Dano Recebido",
			stats = { maxHp = 180, boxDefPct = 5, iceResPct = 7 }
		}
	},
	[5918] = { -- Pirate Knee Breeches
		[12] = {
			power = "Calções Corsários",
			desc = "[Passivo] +16 Velocidade, +3% Esquiva (Recarga global 1.2s) | [Ao abater monstro] +90 Mana (Recarga: 1.5s)",
			stats = { speed = 16, dodgePct = 3, killHealMana = 90 }
		},
		[14] = {
			power = "Passo do Navegador",
			desc = "[Passivo] +16 Velocidade, +3% Esquiva (Recarga global 1.2s) | [Alvo >=4 SQMs] +6% Dano",
			stats = { speed = 16, dodgePct = 3, sniperPct = 6 }
		}
	},
	-- === BOTAS ===
	[9932] = { -- Firewalker Boots
		[11] = {
			power = "Passos de Magma",
			desc = "[Passivo] +15 Velocidade, +3% Esquiva (Recarga global 1.2s), +7% Res. Fogo | [Ao esquivar] +25 Velocidade (2.5s) (Recarga: 2s)",
			stats = { speed = 15, dodgePct = 3, fireResPct = 7 },
			mechanics = {
				{ kind = "dodge_react", id = "i9932_v11_ddg", hasteSpeed = 25, hasteMs = 2500, icdMs = 2000 }
			}
		},
		[15] = {
			power = "Passos Flamejantes",
			desc = "[Passivo] +15 Velocidade, +8% Res. Fogo | [Ao acertar Fogo/Físico: 12% chance] Queimadura de 60/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { speed = 15, fireResPct = 8, burnChance = 12, burnDmg = 60 }
		}
	},
	[6132] = { -- Pair of Soft Boots
		[12] = {
			power = "Fluxo Etéreo",
			desc = "[Passivo] +20 Mana/s, +1 Soul/12s fora de PZ | [Sob Utamo Vita] -6% Dano Recebido",
			stats = { manaRegen = 20, soulRegen = 1, manaShieldEffPct = 6 }
		},
		[13] = {
			power = "Fonte Contínua",
			desc = "[Passivo] +20 Mana/s, +1 Soul/12s fora de PZ, +6% Eficácia de Curas",
			stats = { manaRegen = 20, soulRegen = 1, healAmpPct = 6 }
		}
	},
	[2195] = { -- Boots of Haste
		[14] = {
			power = "Vento Cortante",
			desc = "[Passivo] +25 Velocidade, +4% Esquiva (Recarga global 1.2s) | [Cap livre >=400 oz] +12 Velocidade",
			stats = { speed = 25, dodgePct = 4, capSpeedThreshold = 400, capSpeedBonus = 12 }
		},
		[15] = {
			power = "Passada do Vento",
			desc = "[Passivo] +20 Velocidade, +4% Esquiva (Recarga global 1.2s) | [Ao esquivar] +28 Velocidade (2.5s), +2% Max Mana (Recarga: 2s)",
			stats = { speed = 20, dodgePct = 4 },
			mechanics = {
				{ kind = "dodge_react", id = "i2195_v15_ddg", manaGainPct = 2, hasteSpeed = 28, hasteMs = 2500, icdMs = 2000 }
			}
		}
	},
	[18406] = { -- Prismatic Boots
		[15] = {
			power = "Passada Prismática",
			desc = "[Passivo] +20 Velocidade, +5% Esquiva (Recarga global 1.2s), +6% Res. Death",
			stats = { speed = 20, dodgePct = 5, deathResPct = 6 }
		},
		[16] = {
			power = "Botas Refratárias",
			desc = "[Passivo] +16 Velocidade, +4% Esquiva (Recarga global 1.2s) | [Ao esquivar] Barreira de 6% Max HP (teto 15% HP/750, dura 4s; Recarga: 7s)",
			stats = { speed = 16, dodgePct = 4 },
			mechanics = {
				{ kind = "barrier", id = "i18406_v16_bar", trigger = "on_dodge", durationMs = 4000, pctMaxHp = 6, icdMs = 7000, effect = CONST_ME_MAGIC_BLUE }
			}
		}
	},
	[15410] = { -- Depth Calcei
		[17] = {
			power = "Passos das Profundezas",
			desc = "[Passivo] +15 Velocidade, -4% Dano Recebido, +5% Res. Física | [Alvo <=1 SQM] +5% Dano",
			stats = { speed = 15, reductionPct = 4, closeRangePct = 5, physResPct = 5 }
		},
		[18] = {
			power = "Botas da Trincheira",
			desc = "[Passivo] +2 Shielding, +160 Max HP, -4% Dano Recebido | [Melee <=1 SQM] -6% Dano Recebido",
			stats = { shielding = 2, maxHp = 160, reductionPct = 4, boxDefPct = 6 }
		}
	},
	[11240] = { -- Guardian Boots
		[16] = {
			power = "Passos do Guardião",
			desc = "[Passivo] +15 Velocidade, -4% Dano Recebido | [HP <=45%] -7% Dano Recebido",
			stats = { speed = 15, reductionPct = 4, lowHpDefPct = 7 }
		},
		[17] = {
			power = "Passos Sangrentos",
			desc = "[Passivo] +20 HP/s, +15 Velocidade | [Ao abater monstro] +220 HP, +25 Velocidade (3s) (Recarga: 1.5s)",
			stats = { hpRegen = 20, speed = 15, killHealHp = 220, killHasteSpeed = 25 }
		}
	},
	[2646] = { -- Golden Boots
		[16] = {
			power = "Passos Áureos",
			desc = "[Passivo] +200 Max HP, -3% Dano Recebido, +4% Esquiva (Recarga global 1.2s), +5% Res. Holy",
			stats = { maxHp = 200, reductionPct = 3, dodgePct = 4, holyResPct = 5 }
		},
		[18] = {
			power = "Grevas Douradas",
			desc = "[Passivo] +2 Shielding, +250 Max HP, +6% Dano Holy, 4% Reflexão Holy em Melee <=2 SQMs (teto 15% HP; 50% PvP)",
			stats = { shielding = 2, maxHp = 250, holyPct = 6, reflectPct = 4 }
		}
	},
	[12646] = { -- Draken Boots
		[15] = {
			power = "Botas do Falcoeiro",
			desc = "[Passivo] +22 Velocidade, +4% Esquiva (Recarga global 1.2s) | [Alvo >=4 SQMs] +7% Dano",
			stats = { speed = 22, dodgePct = 4, sniperPct = 7 }
		},
		[17] = {
			power = "Botas Carmesins",
			desc = "[Passivo] +20 Velocidade, +4% Esquiva (Recarga global 1.2s) | [Ao acertar: 20% chance] Eco após 160ms de 35% do golpe em Físico (máx. 410; 50% PvP; Recarga: 2.3s)",
			stats = { speed = 20, dodgePct = 4 },
			mechanics = {
				{ kind = "echo_strike", id = "i12646_v17_echo", chance = 20, pctOfHit = 0.35, maxDmg = 410, delayMs = 160, icdMs = 2300, dmgType = COMBAT_PHYSICALDAMAGE, effect = CONST_ME_HITAREA }
			}
		}
	},
	[7891] = { -- Magma Boots
		[11] = {
			power = "Passo Vulcânico",
			desc = "[Passivo] +12 Velocidade, +5% Dano Fogo, +5% Dano em alvo com DoT | [Ao acertar Fogo/Físico: 14% chance] Queimadura de 60/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { speed = 12, firePct = 5, dotAmpPct = 5, burnChance = 14, burnDmg = 60 }
		},
		[12] = {
			power = "Rastro Ardente",
			desc = "[Passivo] +15 Velocidade, +7% Res. Fogo | [Ao acertar] +1 carga (máx. 4, dura 6.5s, mín. 0.8s/carga); na 4ª explode Fogo 3x3 (110 + 1.4x ML no alvo; 75% em até 3 monstros adjacentes; 50% PvP) (Recarga: 5s)",
			stats = { speed = 15, fireResPct = 7 },
			mechanics = {
				{ kind = "charge", id = "i7891_v12_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 5000, climaxType = "area_burst", baseDmg = 110, scaleStat = "ml", scaleMult = 1.4, dmgType = COMBAT_FIREDAMAGE, effect = CONST_ME_FIREAREA }
			}
		}
	},
	[25412] = { -- Treader of Torment
		[17] = {
			power = "Marcha do Tormento",
			desc = "[Passivo] +2 Melee (Sword/Axe/Club), +15 Velocidade, +3% Life Leech | [HP <=50%] +5% Dano",
			stats = { melee = 2, speed = 15, lifeLeech = 3, lowHpOffPct = 5 }
		},
		[18] = {
			power = "Solado de Ferro",
			desc = "[Passivo] +12 Velocidade, -4% Dano Recebido, 4% Reflexão Holy em Melee <=2 SQMs (teto 15% HP; 50% PvP) | [Melee <=1 SQM] -6% Dano Recebido",
			stats = { speed = 12, reductionPct = 4, boxDefPct = 6, reflectPct = 4 }
		}
	},
	[26133] = { -- Void Boots
		[12] = {
			power = "Passos do Vazio",
			desc = "[Passivo] +22 Velocidade, +5% Dano Death | [Sob Utamo Vita] -6% Dano Recebido",
			stats = { speed = 22, deathPct = 5, manaShieldEffPct = 6 }
		},
		[14] = {
			power = "Caminhada Dimensional",
			desc = "[Passivo] +22 Velocidade, +4% Esquiva (Recarga global 1.2s) | [Alvo >=4 SQMs] +6% Dano",
			stats = { speed = 22, dodgePct = 4, sniperPct = 6 }
		}
	},
	[2358] = { -- Boots of Wallera
		[11] = {
			power = "Velocidade Arcana",
			desc = "[Passivo] +24 Velocidade, +3% Esquiva (Recarga global 1.2s) | [Cap livre >=500 oz] +14 Velocidade",
			stats = { speed = 24, dodgePct = 3, capSpeedThreshold = 500, capSpeedBonus = 14 }
		},
		[15] = {
			power = "Passos Relâmpago",
			desc = "[Passivo] +24 Velocidade, +4% Esquiva (Recarga global 1.2s) | [Ao abater monstro] +20 Velocidade (3s) (Recarga: 1.5s)",
			stats = { speed = 24, dodgePct = 4, killHasteSpeed = 20 }
		}
	},
	[2645] = { -- Steel Boots
		[16] = {
			power = "Botas de Aço",
			desc = "[Passivo] +150 Max HP, +6% Res. Física | [Melee <=1 SQM] -5% Dano Recebido",
			stats = { maxHp = 150, boxDefPct = 5, physResPct = 6 }
		},
		[18] = {
			power = "Botas Blindadas",
			desc = "[Passivo] +2 Shielding, -3% Dano Recebido, +7% Res. Física",
			stats = { shielding = 2, reductionPct = 3, physResPct = 7 }
		}
	},
	[7886] = { -- Terra Boots
		[13] = {
			power = "Botas Telúricas",
			desc = "[Passivo] +14 Velocidade, +5% Dano Terra, +7% Res. Terra",
			stats = { speed = 14, earthPct = 5, earthResPct = 7 }
		},
		[14] = {
			power = "Passos de Raiz",
			desc = "[Passivo] +14 Velocidade, +10% Cura/Mana de Poções, +7% Res. Terra",
			stats = { speed = 14, potionAmpPct = 10, earthResPct = 7 }
		}
	},
	[7892] = { -- Glacier Shoes
		[13] = {
			power = "Sapatos Glaciais",
			desc = "[Passivo] +14 Velocidade, +5% Eficácia de Curas, +7% Res. Gelo",
			stats = { speed = 14, healAmpPct = 5, iceResPct = 7 }
		},
		[14] = {
			power = "Passos da Geada",
			desc = "[Passivo] +15 Velocidade, +5% Dano Gelo, +7% Res. Gelo | [Ao acertar Gelo/Físico: 12% chance] Slow de -26% por 2.6s (Recarga: 1.8s)",
			stats = { speed = 15, icePct = 5, iceResPct = 7, frostSlowChance = 12, frostSlowPct = 26 }
		}
	},
	[7893] = { -- Lightning Boots
		[11] = {
			power = "Botas Voltaicas",
			desc = "[Passivo] +15 Velocidade, +5% Dano Energia, +7% Res. Energia",
			stats = { speed = 15, energyPct = 5, energyResPct = 7 }
		},
		[12] = {
			power = "Botas Tempestuosas",
			desc = "[Passivo] +16 Velocidade, +4% Dano Energia, 2% do dano Death/Energia em Mana (50% PvP), +7% Res. Energia",
			stats = { speed = 16, siphonManaPct = 2, energyPct = 4, energyResPct = 7 }
		}
	},
	[11117] = { -- Crystal Boots
		[16] = {
			power = "Passos Cristalinos",
			desc = "[Passivo] +15 Velocidade, -3% Dano Recebido, +7% Res. Gelo",
			stats = { speed = 15, reductionPct = 3, iceResPct = 7 }
		}
	},
	[11118] = { -- Dragon Scale Boots
		[15] = {
			power = "Botas Escamadas",
			desc = "[Passivo] +16 Velocidade, +7% Res. Fogo | [Alvo >=4 SQMs] +5% Dano",
			stats = { speed = 16, sniperPct = 5, fireResPct = 7 }
		}
	},
	[24637] = { -- Oriental Shoes
		[11] = {
			power = "Sandálias do Deserto",
			desc = "[Passivo] +18 Velocidade, +4% Dano Fogo | [Mana >=70%] +6% Dano",
			stats = { speed = 18, firePct = 4, highManaDmgPct = 6 }
		},
		[13] = {
			power = "Passos Orientais",
			desc = "[Passivo] +18 Velocidade, +6% Eficácia de Curas, +3% Esquiva (Recarga global 1.2s)",
			stats = { speed = 18, healAmpPct = 6, dodgePct = 3 }
		}
	},
	[11303] = { -- Zaoan Shoes
		[11] = {
			power = "Calçados de Zao",
			desc = "[Passivo] +12 Mana/s, +18 Velocidade, +3% Esquiva (Recarga global 1.2s)",
			stats = { manaRegen = 12, speed = 18, dodgePct = 3 }
		},
		[12] = {
			power = "Passo Silencioso",
			desc = "[Passivo] +18 Velocidade, +4% Esquiva (Recarga global 1.2s) | [Ao acertar Death/Energia/Físico: 12% chance] Maldição de 60/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { speed = 18, dodgePct = 4, curseChance = 12, curseDmg = 60 }
		}
	},
	[24742] = { -- Badger Boots
		[13] = {
			power = "Botas do Texugo",
			desc = "[Passivo] +15 Velocidade, +4% Dano Terra | [Ao usar poção] +160 HP (Recarga: 8s)",
			stats = { speed = 15, earthPct = 4, potionExtraHp = 160 }
		},
		[14] = {
			power = "Passos Ágeis",
			desc = "[Passivo] +18 Velocidade, +4% Esquiva (Recarga global 1.2s) | [Cap livre >=500 oz] +12 Velocidade",
			stats = { speed = 18, dodgePct = 4, capSpeedThreshold = 500, capSpeedBonus = 12 }
		}
	},
	[5462] = { -- Pirate Boots
		[12] = {
			power = "Botas do Capitão",
			desc = "[Passivo] +16 Velocidade | [Ao abater monstro] +110 Mana, +20 Velocidade (3s) (Recarga: 1.5s)",
			stats = { speed = 16, killHealMana = 110, killHasteSpeed = 20 }
		},
		[13] = {
			power = "Passos Marítimos",
			desc = "[Passivo] +16 Velocidade, +10% Cura/Mana de Poções, +3% Esquiva (Recarga global 1.2s)",
			stats = { speed = 16, potionAmpPct = 10, dodgePct = 3 }
		}
	},
	[7457] = { -- Fur Boots
		[11] = {
			power = "Botas de Pele",
			desc = "[Passivo] +140 Max HP, +8% Res. Gelo | [HP <=45%] -6% Dano Recebido",
			stats = { maxHp = 140, lowHpDefPct = 6, iceResPct = 8 }
		},
		[14] = {
			power = "Botas Nórdicas",
			desc = "[Passivo] +5% Dano Gelo, +6% Dano em alvo com Slow, +8% Res. Gelo",
			stats = { icePct = 5, ccAmpPct = 6, iceResPct = 8 }
		}
	},
	[23540] = { -- Metal Spats
		[16] = {
			power = "Polainas Metálicas",
			desc = "[Passivo] +14 Velocidade, +6% Res. Física | [Melee <=1 SQM] -5% Dano Recebido",
			stats = { speed = 14, boxDefPct = 5, physResPct = 6 }
		},
		[17] = {
			power = "Polainas de Guerra",
			desc = "[Passivo] +14 Velocidade, +6% Res. Física | [Alvo <=1 SQM] +5% Dano",
			stats = { speed = 14, closeRangePct = 5, physResPct = 6 }
		}
	},
	[12498] = { -- Fish Tail
		[12] = {
			power = "Cauda Abissal",
			desc = "[Passivo] +18 Velocidade, +3% Esquiva (Recarga global 1.2s) | [Sob Utamo Vita] -6% Dano Recebido",
			stats = { speed = 18, manaShieldEffPct = 6, dodgePct = 3 }
		},
		[13] = {
			power = "Cauda das Profundezas",
			desc = "[Passivo] +18 Velocidade, +6% Eficácia de Curas, +6% Res. Gelo",
			stats = { speed = 18, healAmpPct = 6, iceResPct = 6 }
		}
	},
	-- === ANEIS ===
	[2123] = { -- Ring of the Sky
		[11] = {
			power = "Anel do Sol Nascente",
			desc = "[Passivo] +2 ML, +5% Dano Fogo | [Ao acertar] +1 carga (máx. 4, dura 6.5s, mín. 0.8s/carga); na 4ª causa 115 + 1.5x ML Fogo no alvo (50% PvP) (Recarga: 4.5s)",
			stats = { ml = 2, firePct = 5 },
			mechanics = {
				{ kind = "charge", id = "i2123_v11_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 4500, climaxType = "burst", baseDmg = 115, scaleStat = "ml", scaleMult = 1.5, dmgType = COMBAT_FIREDAMAGE, effect = CONST_ME_FIREAREA }
			}
		},
		[13] = {
			power = "Aliança Celeste",
			desc = "[Passivo] +2 ML, +6% Eficácia de Curas | [Ao curar] Restaura +45 Mana (Recarga: 2.5s)",
			stats = { ml = 2, healAmpPct = 6 },
			mechanics = {
				{ kind = "mana_refund", id = "i2123_v13_mrf", trigger = "heal", refundMana = 45, icdMs = 2500, effect = CONST_ME_MAGIC_GREEN }
			}
		}
	},
	[29003] = { -- Butterfly Ring
		[13] = {
			power = "Asas da Primavera",
			desc = "[Passivo] +1 ML, +6% Eficácia de Curas | [Ao abater monstro] +120 Mana, +20 Velocidade (3s) (Recarga: 1.5s)",
			stats = { ml = 1, healAmpPct = 6, killHealMana = 120, killHasteSpeed = 20 }
		},
		[14] = {
			power = "Vórtice Borboleta",
			desc = "[Passivo] +1 ML, +4% Dano Gelo, +4% Esquiva (Recarga global 1.2s) | [Ao esquivar] +26 Velocidade (2.5s) (Recarga: 2s)",
			stats = { ml = 1, icePct = 4, dodgePct = 4 },
			mechanics = {
				{ kind = "dodge_react", id = "i29003_v14_ddg", hasteSpeed = 26, hasteMs = 2500, icdMs = 2000 }
			}
		}
	},
	[2169] = { -- Time Ring
		[14] = {
			power = "Distorção Temporal",
			desc = "[Passivo] +18 Velocidade, +4% Esquiva (Recarga global 1.2s) | [Ao acertar: 20% chance] Eco após 160ms de 36% do golpe em Gelo (máx. 420; 50% PvP; Recarga: 2.3s)",
			stats = { speed = 18, dodgePct = 4 },
			mechanics = {
				{ kind = "echo_strike", id = "i2169_v14_echo", chance = 20, pctOfHit = 0.36, maxDmg = 420, delayMs = 160, icdMs = 2300, dmgType = COMBAT_ICEDAMAGE, effect = CONST_ME_ICETORNADO }
			}
		},
		[15] = {
			power = "Pulso Temporal",
			desc = "[Passivo] +20 Velocidade, +3% Chance Crítica | [Ao acertar: 20% chance] Eco após 160ms de 36% do golpe em Físico (máx. 420; 50% PvP; Recarga: 2.3s)",
			stats = { speed = 20, critChance = 3 },
			mechanics = {
				{ kind = "echo_strike", id = "i2169_v15_echo", chance = 20, pctOfHit = 0.36, maxDmg = 420, delayMs = 160, icdMs = 2300, dmgType = COMBAT_PHYSICALDAMAGE, effect = CONST_ME_HITAREA }
			}
		}
	},
	[18408] = { -- Prismatic Ring
		[16] = {
			power = "Selo Inquebrável",
			desc = "[Passivo] -3% Dano Recebido, +4% Esquiva (Recarga global 1.2s), +6% Res. Energia",
			stats = { reductionPct = 3, dodgePct = 4, energyResPct = 6 }
		},
		[18] = {
			power = "Círculo Guardião",
			desc = "[Passivo] -4% Dano Recebido | [HP <=45%] -8% Dano Recebido | [Ao sofrer golpe >=4% Max HP] Barreira de 7% Max HP (teto 15% HP/750, dura 4.5s; Recarga: 8s)",
			stats = { reductionPct = 4, lowHpDefPct = 8 },
			mechanics = {
				{ kind = "barrier", id = "i18408_v18_bar", trigger = "on_hurt", durationMs = 4500, minHitPct = 4, pctMaxHp = 7, icdMs = 8000, effect = CONST_ME_HOLYDAMAGE }
			}
		}
	},
	[26185] = { -- Ring of Blue Plasma
		[15] = {
			power = "Sinete de Plasma Azul",
			desc = "[Passivo] +2 Distance, +4% Chance Crítica | [Mana >=70%] +7% Dano",
			stats = { distance = 2, critChance = 4, highManaDmgPct = 7 }
		},
		[16] = {
			power = "Sinete do Baluarte Azul",
			desc = "[Passivo] +2 Distance, +16 Mana/s, -3% Dano Recebido",
			stats = { distance = 2, manaRegen = 16, reductionPct = 3 }
		}
	},
	[26187] = { -- Ring of Green Plasma
		[13] = {
			power = "Sinete Vital",
			desc = "[Passivo] +1 ML, +15 Mana/s, +7% Eficácia de Curas | [Ao acertar] Pulso Vital em aliado ferido a 4 SQMs: cura 110 + 1.3x ML (50% solo; Recarga: 4.5s)",
			stats = { ml = 1, manaRegen = 15, healAmpPct = 7 },
			mechanics = {
				{ kind = "ally_pulse", id = "i26187_v13_pls", trigger = "hit", healBase = 110, scaleStat = "ml", scaleMult = 1.3, soloFactor = 0.5, radius = 4, icdMs = 4500, effect = CONST_ME_MAGIC_GREEN }
			}
		},
		[14] = {
			power = "Sinete Esmeralda",
			desc = "[Passivo] +2 ML, +5% Dano Gelo | [Alvo >=4 SQMs] +6% Dano",
			stats = { ml = 2, icePct = 5, sniperPct = 6 }
		}
	},
	[26189] = { -- Ring of Red Plasma
		[17] = {
			power = "Sinete da Carnificina",
			desc = "[Passivo] +3 Melee (Sword/Axe/Club), +10% Dano Crítico, +6% Dano em alvo com DoT | [Ao acertar Físico: 12% chance] Sangramento de 65/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { melee = 3, critDamage = 10, dotAmpPct = 6, bleedChance = 12, bleedDmg = 65 }
		},
		[18] = {
			power = "Sinete do Bastião Rubro",
			desc = "[Passivo] +3 Shielding, -3% Dano Recebido | [Melee <=1 SQM] -5% Dano Recebido",
			stats = { shielding = 3, reductionPct = 3, boxDefPct = 5 }
		}
	},
	[22516] = { -- Ring of Ending
		[12] = {
			power = "Elo da Entropia",
			desc = "[Passivo] +2 ML | [Ao acertar Death/Energia/Físico: 14% chance] Maldição de 70/s por 3s (50% PvP; Recarga: 1.6s) | [Ao abater monstro] +160 Mana (Recarga: 1.5s) | [Ao abater monstro: 35% chance] +1 Soul (Recarga: 12s)",
			stats = { ml = 2, curseChance = 14, curseDmg = 70, killHealMana = 160, killSoulChance = 35 }
		},
		[17] = {
			power = "Banda da Finalidade",
			desc = "[Passivo] +2 Melee (Sword/Axe/Club), +8% Pen. Armadura | [HP <=50%] +8% Dano | [Trade-off] +5% Dano Recebido",
			stats = { melee = 2, armorPenPct = 8, lowHpOffPct = 8, berserkTakenPct = 5 }
		}
	},
	[2164] = { -- Might Ring
		[16] = {
			power = "Anel da Resistência",
			desc = "[Passivo] -4% Dano Recebido, +6% Res. Física | [HP <=45%] -7% Dano Recebido",
			stats = { reductionPct = 4, lowHpDefPct = 7, physResPct = 6 }
		},
		[18] = {
			power = "Dedo da Égide",
			desc = "[Passivo] -3% Dano Recebido | [Ao sofrer golpe >=12% Max HP deixando HP <=28%] -35% Dano do golpe, limpa Sangramento/Slow e Barreira de 11% Max HP (máx. 750, dura 4.5s; Recarga: 50s)",
			stats = { reductionPct = 3 },
			mechanics = {
				{ kind = "last_stand", id = "i2164_v18_ls", thresholdPct = 28, hitMitigatePct = 35, cleanse = true, barrierPct = 11, icdMs = 50000, effect = CONST_ME_HOLYAREA }
			}
		}
	},
	[6300] = { -- Death Ring
		[12] = {
			power = "Anel do Ocaso",
			desc = "[Passivo] +5% Dano Death, +5% Dano em alvo <=40% HP, +6% Dano em alvo com DoT | [Ao abater monstro] +60 Mana (Recarga: 1.5s)",
			stats = { deathPct = 5, executePct = 5, dotAmpPct = 6, killHealMana = 60 }
		},
		[17] = {
			power = "Selo da Ceifa",
			desc = "[Passivo] +3% Chance Crítica, +4% Dano em alvo <=40% HP | [Ao abater monstro] +80 HP (Recarga: 1.5s) | [Ao usar poção] +10% Dano fora de PZ (4s) (Recarga: 8s)",
			stats = { critChance = 3, executePct = 4, killHealHp = 80, potionFuryPct = 10 }
		}
	},
	[2167] = { -- Energy Ring
		[11] = {
			power = "Anel da Sobrecarga",
			desc = "[Passivo] +1 ML, +5% Dano Energia | [Sob Utamo Vita] -8% Dano Recebido",
			stats = { ml = 1, energyPct = 5, manaShieldEffPct = 8 }
		},
		[12] = {
			power = "Circuito Utamo",
			desc = "[Passivo] +1 ML | [Sob Utamo Vita] -10% Dano Recebido | [Ao sofrer golpe sob Utamo Vita] +45 Mana (Recarga: 2.6s)",
			stats = { ml = 1, manaShieldEffPct = 10 },
			mechanics = {
				{ kind = "mana_shield_absorb", id = "i2167_v12_msa", manaRestore = 45, icdMs = 2600, effect = CONST_ME_ENERGYHIT }
			}
		}
	},
	[2168] = { -- Life Ring
		[13] = {
			power = "Anel da Seiva",
			desc = "[Passivo] +24 HP/s, +16 Mana/s, +5% Eficácia de Curas",
			stats = { hpRegen = 24, manaRegen = 16, healAmpPct = 5 }
		},
		[16] = {
			power = "Aliança Vital",
			desc = "[Passivo] +160 Max HP, +25 HP/s | [Ao usar poção] +150 HP (Recarga: 8s)",
			stats = { maxHp = 160, hpRegen = 25, potionExtraHp = 150 }
		}
	},
	[2214] = { -- Ring of Healing
		[13] = {
			power = "Anel Curativo",
			desc = "[Passivo] +18 Mana/s, +10% Cura/Mana de Poções, +7% Eficácia de Curas",
			stats = { manaRegen = 18, potionAmpPct = 10, healAmpPct = 7 }
		},
		[14] = {
			power = "Elixir Anelar",
			desc = "[Passivo] +20 Mana/s | [Ao usar poção] +130 Mana, limpa 1 debuff (DoT/Slow) (Recarga: 8s)",
			stats = { manaRegen = 20, potionExtraMana = 130, potionCleanse = true }
		}
	},
	[2165] = { -- Stealth Ring
		[12] = {
			power = "Sombra Furtiva",
			desc = "[Passivo] +14 Velocidade, 2% do dano Death/Energia em Mana (50% PvP), +4% Esquiva (Recarga global 1.2s)",
			stats = { speed = 14, siphonManaPct = 2, dodgePct = 4 }
		},
		[15] = {
			power = "Anel da Emboscada",
			desc = "[Passivo] +2 Distance, +4% Esquiva (Recarga global 1.2s) | [Alvo >=4 SQMs] +6% Dano",
			stats = { distance = 2, dodgePct = 4, sniperPct = 6 }
		}
	},
	[2166] = { -- Power Ring
		[15] = {
			power = "Anel de Impacto",
			desc = "[Passivo] +2 Distance, +9% Pen. Armadura | [Alvo <=1 SQM] +6% Dano",
			stats = { distance = 2, armorPenPct = 9, closeRangePct = 6 }
		},
		[17] = {
			power = "Anel do Colosso",
			desc = "[Passivo] +2 Melee (Sword/Axe/Club), +7% Dano Crítico | [Alvo <=1 SQM] +6% Dano",
			stats = { melee = 2, critDamage = 7, closeRangePct = 6 }
		}
	},
	[2207] = { -- Sword Ring
		[18] = {
			power = "Aliança da Lâmina",
			desc = "[Passivo] +2 Sword, +2 Shielding, +4% Dano extra Holy em golpe Físico puro (50% PvP)",
			stats = { sword = 2, shielding = 2, holyProcPct = 4 }
		}
	},
	[2208] = { -- Axe Ring
		[16] = {
			power = "Anel do Machado",
			desc = "[Passivo] +1 Distance, +10% Pen. Armadura | [Ao acertar Físico: 12% chance] Sangramento de 65/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { distance = 1, armorPenPct = 10, bleedChance = 12, bleedDmg = 65 }
		}
	},
	[2209] = { -- Club Ring
		[14] = {
			power = "Anel de Impacto Arcano",
			desc = "[Passivo] +1 ML, +4% Dano Gelo | [Ao acertar Gelo/Físico: 14% chance] Slow de -26% por 2.6s (Recarga: 1.8s)",
			stats = { ml = 1, icePct = 4, frostSlowChance = 14, frostSlowPct = 26 }
		}
	},
	[2213] = { -- Dwarven Ring
		[11] = {
			power = "Anel de Pedra",
			desc = "[Passivo] +1 ML, +6% Res. Física | [HP <=45%] -6% Dano Recebido",
			stats = { ml = 1, lowHpDefPct = 6, physResPct = 6 }
		},
		[16] = {
			power = "Banda Anã",
			desc = "[Passivo] +150 Max HP, +6% Res. Física | [Melee <=1 SQM] -5% Dano Recebido",
			stats = { maxHp = 150, boxDefPct = 5, physResPct = 6 }
		}
	},
	[2179] = { -- Gold Ring
		[11] = {
			power = "Aro Dourado",
			desc = "[Passivo] +1 ML, +3% Chance Crítica | [Mana >=70%] +6% Dano",
			stats = { ml = 1, critChance = 3, highManaDmgPct = 6 }
		},
		[15] = {
			power = "Anel Áureo",
			desc = "[Passivo] +2 Distance, +3% Chance Crítica, +5% Dano Holy",
			stats = { distance = 2, critChance = 3, holyPct = 5 }
		}
	},
	[2124] = { -- Crystal Ring
		[11] = {
			power = "Anel de Quartzo",
			desc = "[Passivo] +1 ML, +5% Dano Energia | [Ao acertar Energia/Físico: 10% chance] Raio em até 2 monstros (2 SQMs) por 65 Energia (Recarga: 1.6s)",
			stats = { ml = 1, energyPct = 5, chainShockChance = 10, chainShockDmg = 65 }
		},
		[14] = {
			power = "Selo Cristalino",
			desc = "[Passivo] +1 ML, +5% Dano Gelo, +7% Dano em alvo com Slow",
			stats = { ml = 1, icePct = 5, ccAmpPct = 7 }
		}
	},
	[10310] = { -- Claw of 'The Noxious Spawn'
		[13] = {
			power = "Garra Peçonhenta",
			desc = "[Passivo] +1 ML, +5% Dano Terra, +7% Dano em alvo com DoT | [Ao acertar Terra/Físico: 15% chance] Veneno de 65/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { ml = 1, earthPct = 5, dotAmpPct = 7, poisonChance = 15, poisonDmg = 65 }
		},
		[14] = {
			power = "Presa Tóxica",
			desc = "[Passivo] +1 ML, +8% Dano em alvo com DoT | [Ao acertar Terra/Físico: 14% chance] Veneno de 60/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { ml = 1, dotAmpPct = 8, poisonChance = 14, poisonDmg = 60 }
		}
	},
	[8752] = { -- The Ring of the Count
		[12] = {
			power = "Anel do Conde",
			desc = "[Passivo] +1 ML, +3% Life Leech, +5% Dano Death",
			stats = { ml = 1, lifeLeech = 3, deathPct = 5 }
		},
		[17] = {
			power = "Selo Draculino",
			desc = "[Passivo] +4% Life Leech | [Ao acertar Físico: 12% chance] Sangramento de 70/s por 3s (50% PvP; Recarga: 1.6s) | [Ao abater monstro] +160 HP (Recarga: 1.5s)",
			stats = { lifeLeech = 4, bleedChance = 12, bleedDmg = 70, killHealHp = 160 }
		}
	},
	[2357] = { -- Ring of Wishes
		[11] = {
			power = "Anel dos Desejos",
			desc = "[Passivo] +2 ML, +1 Soul/12s fora de PZ | [Ao abater monstro: 25% chance] +1 Soul (Recarga: 12s)",
			stats = { ml = 2, soulRegen = 1, killSoulChance = 25 }
		},
		[13] = {
			power = "Desejo Silvestre",
			desc = "[Passivo] +1 ML, +7% Eficácia de Curas | [Ao curar] Pulso Vital em aliado ferido a 4 SQMs: cura 115 + 1.4x ML (50% solo; Recarga: 4.5s)",
			stats = { ml = 1, healAmpPct = 7 },
			mechanics = {
				{ kind = "ally_pulse", id = "i2357_v13_pls", trigger = "heal", healBase = 115, scaleStat = "ml", scaleMult = 1.4, soloFactor = 0.5, radius = 4, icdMs = 4500, effect = CONST_ME_MAGIC_GREEN }
			}
		}
	},
	[7697] = { -- Signet Ring
		[15] = {
			power = "Sinete do Arauto",
			desc = "[Passivo] +2 Distance, +12 Velocidade, +4% Dano extra Holy em golpe Físico puro (50% PvP)",
			stats = { distance = 2, speed = 12, holyProcPct = 4 }
		},
		[18] = {
			power = "Sinete Templário",
			desc = "[Passivo] +2 Shielding, +5% Dano Holy, 4% Reflexão Holy em Melee <=2 SQMs (teto 15% HP; 50% PvP)",
			stats = { shielding = 2, holyPct = 5, reflectPct = 4 }
		}
	},
	[21693] = { -- Horn
		[16] = {
			power = "Corneta de Guerra",
			desc = "[Passivo] +160 Max HP | [Melee <=1 SQM] -5% Dano Recebido | [Ao usar poção] +7% Dano fora de PZ (4s) (Recarga: 8s)",
			stats = { maxHp = 160, boxDefPct = 5, potionFuryPct = 7 }
		}
	},
	-- === AMULETOS ===
	[8266] = { -- Koshei's Ancient Amulet
		[12] = {
			power = "Pacto da Filactéria",
			desc = "[Passivo] +6% Dano Death, 3% do dano Death/Energia em Mana (50% PvP) | [Ao sofrer golpe >=12% Max HP deixando HP <=28%] -35% Dano do golpe, limpa Sangramento/Slow e Barreira de 10% Max HP (máx. 750, dura 4.5s; Recarga: 50s)",
			stats = { siphonManaPct = 3, deathPct = 6 },
			mechanics = {
				{ kind = "last_stand", id = "i8266_v12_ls", thresholdPct = 28, hitMitigatePct = 35, cleanse = true, barrierPct = 10, icdMs = 50000, effect = CONST_ME_MORTAREA }
			}
		}
	},
	[26182] = { -- Collar of Blue Plasma
		[15] = {
			power = "Amuleto Astral",
			desc = "[Passivo] +2 Distance, +10% Cura/Mana de Poções, +4% Dano extra Holy em golpe Físico puro (50% PvP) | [Ao usar poção] +120 Mana (Recarga: 8s)",
			stats = { distance = 2, potionAmpPct = 10, holyProcPct = 4, potionExtraMana = 120 }
		},
		[16] = {
			power = "Colar do Bastião",
			desc = "[Passivo] +2 Distance, +200 Max HP, +10% Cura/Mana de Poções | [Ao usar poção] Barreira de 6% Max HP fora de PZ (máx. 750, dura 4.5s) (Recarga: 8s)",
			stats = { distance = 2, maxHp = 200, potionAmpPct = 10, potionBarrierPct = 6 }
		}
	},
	[26199] = { -- Collar of Green Plasma
		[13] = {
			power = "Infusão Esmeralda",
			desc = "[Passivo] +1 ML, +12% Cura/Mana de Poções, +8% Eficácia de Curas | [Ao usar poção] limpa 1 debuff (DoT/Slow) (Recarga: 8s)",
			stats = { ml = 1, potionAmpPct = 12, healAmpPct = 8, potionCleanse = true }
		},
		[14] = {
			power = "Colar Boreal",
			desc = "[Passivo] +2 ML, +10% Cura/Mana de Poções, +5% Dano Gelo | [Ao usar poção] +130 Mana (Recarga: 8s)",
			stats = { ml = 2, potionAmpPct = 10, icePct = 5, potionExtraMana = 130 }
		}
	},
	[18402] = { -- Gill Necklace
		[14] = {
			power = "Colar das Marés",
			desc = "[Passivo] +1 ML, +10% Cura/Mana de Poções, +5% Dano Gelo | [Ao usar poção] Barreira de 6% Max HP fora de PZ (máx. 750, dura 4.5s) (Recarga: 8s)",
			stats = { ml = 1, potionAmpPct = 10, icePct = 5, potionBarrierPct = 6 }
		}
	},
	[30800] = { -- Foxtail Amulet
		[16] = {
			power = "Guarda da Raposa",
			desc = "[Passivo] +8% Cura/Mana de Poções, -4% Dano Recebido, +3% Esquiva (Recarga global 1.2s) | [Ao usar poção] +20 Velocidade (3.5s) (Recarga: 8s)",
			stats = { potionAmpPct = 8, reductionPct = 4, dodgePct = 3, potionSpeed = 20 }
		},
		[18] = {
			power = "Bastião Vulpino",
			desc = "[Passivo] +2 Shielding, -4% Dano Recebido, 4% Reflexão Holy em Melee <=2 SQMs (teto 15% HP; 50% PvP), +8% Res. Física",
			stats = { shielding = 2, reductionPct = 4, reflectPct = 4, physResPct = 8 }
		}
	},
	[26184] = { -- Collar of Red Plasma
		[17] = {
			power = "Coração Rubro",
			desc = "[Passivo] +2 Melee (Sword/Axe/Club), +3% Life Leech, +12% Cura/Mana de Poções | [Ao usar poção] +8% Dano fora de PZ (4s) (Recarga: 8s)",
			stats = { melee = 2, lifeLeech = 3, potionAmpPct = 12, potionFuryPct = 8 }
		},
		[18] = {
			power = "Colar Rubro Blindado",
			desc = "[Passivo] +2 Shielding, +220 Max HP, +12% Cura/Mana de Poções | [Ao usar poção] Barreira de 6% Max HP fora de PZ (máx. 750, dura 4.5s) (Recarga: 8s)",
			stats = { shielding = 2, maxHp = 220, potionAmpPct = 12, potionBarrierPct = 6 }
		}
	},
	[25423] = { -- Ferumbras' Amulet
		[11] = {
			power = "Relíquia Pírica",
			desc = "[Passivo] +2 ML, +3% Mana Leech, +5% Dano Fogo | [Ao atacar] Restaura +50 Mana (Recarga: 2.2s)",
			stats = { ml = 2, manaLeech = 3, firePct = 5 },
			mechanics = {
				{ kind = "mana_refund", id = "i25423_v11_mrf", trigger = "attack", refundMana = 50, icdMs = 2200, effect = CONST_ME_MAGIC_BLUE }
			}
		},
		[12] = {
			power = "Relíquia Sombria",
			desc = "[Passivo] +2 ML, +3% Mana Leech, +7% Res. Death | [Sob Utamo Vita] -10% Dano Recebido",
			stats = { ml = 2, manaLeech = 3, manaShieldEffPct = 10, deathResPct = 7 }
		}
	},
	[23554] = { -- Glooth Amulet
		[13] = {
			power = "Catalisador Alquímico",
			desc = "[Passivo] +14% Cura/Mana de Poções, +6% Eficácia de Curas | [Ao usar poção] +240 HP (Recarga: 8s)",
			stats = { potionAmpPct = 14, healAmpPct = 6, potionExtraHp = 240 }
		},
		[14] = {
			power = "Frasco Criogênico",
			desc = "[Passivo] +14% Cura/Mana de Poções, +4% Dano Gelo | [Ao usar poção] +140 Mana (Recarga: 8s)",
			stats = { potionAmpPct = 14, icePct = 4, potionExtraMana = 140 }
		}
	},
	[15403] = { -- Necklace of the Deep
		[14] = {
			power = "Pérola Abissal",
			desc = "[Passivo] +4% Dano Gelo, +8% Res. Gelo | [Sob Utamo Vita] -10% Dano Recebido",
			stats = { icePct = 4, manaShieldEffPct = 10, iceResPct = 8 }
		},
		[18] = {
			power = "Baluarte Abissal",
			desc = "[Passivo] +200 Max HP, -4% Dano Recebido, +6% Res. Death | [HP <=45%] -10% Dano Recebido",
			stats = { maxHp = 200, reductionPct = 4, lowHpDefPct = 10, deathResPct = 6 }
		}
	},
	[18407] = { -- Prismatic Necklace
		[15] = {
			power = "Talismã Prismático",
			desc = "[Passivo] +2 Distance, +15 Velocidade, +4% Esquiva (Recarga global 1.2s) | [Ao esquivar] Barreira de 6% Max HP (teto 15% HP/750, dura 4s; Recarga: 7s)",
			stats = { distance = 2, speed = 15, dodgePct = 4 },
			mechanics = {
				{ kind = "barrier", id = "i18407_v15_bar", trigger = "on_dodge", durationMs = 4000, pctMaxHp = 6, icdMs = 7000, effect = CONST_ME_MAGIC_BLUE }
			}
		},
		[16] = {
			power = "Talismã Sentinela",
			desc = "[Passivo] +10% Cura/Mana de Poções, -4% Dano Recebido | [HP <=45%] -8% Dano Recebido | [Ao usar poção] Barreira de 6% Max HP fora de PZ (máx. 750, dura 4.5s) (Recarga: 8s)",
			stats = { potionAmpPct = 10, reductionPct = 4, lowHpDefPct = 8, potionBarrierPct = 6 }
		}
	},
	[10219] = { -- Sacred Tree Amulet
		[13] = {
			power = "Bênção da Árvore Sagrada",
			desc = "[Passivo] +6% Eficácia de Curas, +5% Dano Terra | [Ao sofrer golpe >=12% Max HP deixando HP <=30%] -30% Dano do golpe, limpa Sangramento/Slow e Barreira de 10% Max HP (máx. 750, dura 4.5s; Recarga: 50s)",
			stats = { healAmpPct = 6, earthPct = 5 },
			mechanics = {
				{ kind = "last_stand", id = "i10219_v13_ls", thresholdPct = 30, hitMitigatePct = 30, cleanse = true, barrierPct = 10, icdMs = 50000, effect = CONST_ME_PLANTATTACK }
			}
		},
		[16] = {
			power = "Escudo de Seiva",
			desc = "[Passivo] -4% Dano Recebido, +7% Res. Terra | [Ao sofrer golpe >=4% Max HP] Barreira de 6% Max HP (teto 15% HP/750, dura 4.5s; Recarga: 9s)",
			stats = { reductionPct = 4, earthResPct = 7 },
			mechanics = {
				{ kind = "barrier", id = "i10219_v16_bar", trigger = "on_hurt", durationMs = 4500, minHitPct = 4, pctMaxHp = 6, icdMs = 9000, effect = CONST_ME_GREEN_RINGS }
			}
		}
	},
	[2197] = { -- Stone Skin Amulet
		[11] = {
			power = "Pele de Pedra Arcana",
			desc = "[Passivo] +8% Res. Física, +7% Res. Death | [HP <=45%] -6% Dano Recebido",
			stats = { lowHpDefPct = 6, deathResPct = 7, physResPct = 8 }
		},
		[18] = {
			power = "Amuleto Rochoso",
			desc = "[Passivo] -4% Dano Recebido, +8% Res. Física | [Melee <=1 SQM] -5% Dano Recebido",
			stats = { reductionPct = 4, boxDefPct = 5, physResPct = 8 }
		}
	},
	[2173] = { -- Amulet of Loss
		[11] = {
			power = "Salvaguarda Espiritual",
			desc = "[Passivo] +1 ML | [Sob Utamo Vita] -8% Dano Recebido | [Ao usar poção] +120 Mana (Recarga: 8s)",
			stats = { ml = 1, manaShieldEffPct = 8, potionExtraMana = 120 }
		},
		[15] = {
			power = "Talismã da Preservação",
			desc = "[Passivo] +1 Distance, +4% Esquiva (Recarga global 1.2s) | [Ao usar poção] Barreira de 6% Max HP fora de PZ (máx. 750, dura 4.5s) (Recarga: 8s)",
			stats = { distance = 1, dodgePct = 4, potionBarrierPct = 6 }
		}
	},
	[2171] = { -- Platinum Amulet
		[15] = {
			power = "Medalhão de Platina",
			desc = "[Passivo] +2 Distance, +8% Pen. Armadura, +5% Res. Física",
			stats = { distance = 2, armorPenPct = 8, physResPct = 5 }
		},
		[17] = {
			power = "Amuleto de Platina",
			desc = "[Passivo] +2 Melee (Sword/Axe/Club), +160 Max HP, +6% Res. Física",
			stats = { melee = 2, maxHp = 160, physResPct = 6 }
		}
	},
	[2198] = { -- Elven Amulet
		[13] = {
			power = "Amuleto dos Elfos",
			desc = "[Passivo] +1 ML, +6% Eficácia de Curas, +3% Esquiva (Recarga global 1.2s)",
			stats = { ml = 1, healAmpPct = 6, dodgePct = 3 }
		},
		[15] = {
			power = "Talismã Élfico",
			desc = "[Passivo] +2 Distance, +14 Velocidade, +4% Esquiva (Recarga global 1.2s)",
			stats = { distance = 2, speed = 14, dodgePct = 4 }
		}
	},
	[7887] = { -- Terra Amulet
		[13] = {
			power = "Talismã Telúrico",
			desc = "[Passivo] +1 ML, +5% Dano Terra, +8% Res. Terra",
			stats = { ml = 1, earthPct = 5, earthResPct = 8 }
		},
		[16] = {
			power = "Amuleto de Terra",
			desc = "[Passivo] +150 Max HP, +8% Res. Terra | [Melee <=1 SQM] -5% Dano Recebido",
			stats = { maxHp = 150, boxDefPct = 5, earthResPct = 8 }
		}
	},
	[7888] = { -- Glacier Amulet
		[13] = {
			power = "Amuleto da Geleira",
			desc = "[Passivo] +1 ML, +5% Eficácia de Curas, +8% Res. Gelo",
			stats = { ml = 1, healAmpPct = 5, iceResPct = 8 }
		},
		[14] = {
			power = "Pingente Glacial",
			desc = "[Passivo] +1 ML, +5% Dano Gelo, +6% Dano em alvo com Slow, +8% Res. Gelo",
			stats = { ml = 1, icePct = 5, ccAmpPct = 6, iceResPct = 8 }
		}
	},
	[7889] = { -- Lightning Pendant
		[11] = {
			power = "Pingente Voltaico",
			desc = "[Passivo] +1 ML, +5% Dano Energia, +8% Res. Energia | [Ao acertar Energia/Físico: 10% chance] Raio em até 2 monstros (2 SQMs) por 65 Energia (Recarga: 1.6s)",
			stats = { ml = 1, energyPct = 5, energyResPct = 8, chainShockChance = 10, chainShockDmg = 65 }
		},
		[12] = {
			power = "Condutor Elétrico",
			desc = "[Passivo] +1 ML, +5% Dano Energia, 2% do dano Death/Energia em Mana (50% PvP), +8% Res. Energia",
			stats = { ml = 1, siphonManaPct = 2, energyPct = 5, energyResPct = 8 }
		}
	},
	[7890] = { -- Magma Amulet
		[11] = {
			power = "Amuleto Magmático",
			desc = "[Passivo] +1 ML, +5% Dano Fogo, +8% Res. Fogo | [Ao acertar Fogo/Físico: 12% chance] Queimadura de 60/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { ml = 1, firePct = 5, fireResPct = 8, burnChance = 12, burnDmg = 60 }
		},
		[17] = {
			power = "Medalhão de Magma",
			desc = "[Passivo] +2 Melee (Sword/Axe/Club), +4% Dano Fogo, +8% Res. Fogo",
			stats = { melee = 2, firePct = 4, fireResPct = 8 }
		}
	},
	[10218] = { -- Bonfire Amulet
		[11] = {
			power = "Amuleto da Fogueira",
			desc = "[Passivo] +1 ML, +5% Dano Fogo, +6% Dano em alvo com DoT, +8% Res. Fogo",
			stats = { ml = 1, firePct = 5, dotAmpPct = 6, fireResPct = 8 }
		}
	},
	[10220] = { -- Leviathan's Amulet
		[14] = {
			power = "Amuleto do Leviatã",
			desc = "[Passivo] +1 ML, +5% Dano Gelo, +8% Res. Gelo | [Ao acertar Gelo/Físico: 14% chance] Slow de -28% por 2.6s (Recarga: 1.8s)",
			stats = { ml = 1, icePct = 5, iceResPct = 8, frostSlowChance = 14, frostSlowPct = 28 }
		},
		[16] = {
			power = "Escama do Leviatã",
			desc = "[Passivo] +200 Max HP, -3% Dano Recebido, +8% Res. Gelo",
			stats = { maxHp = 200, reductionPct = 3, iceResPct = 8 }
		}
	},
	[10221] = { -- Shockwave Amulet
		[12] = {
			power = "Amuleto Sísmico",
			desc = "[Passivo] +1 ML, +5% Dano Energia, +8% Res. Energia | [Mana >=70%] +6% Dano",
			stats = { ml = 1, energyPct = 5, highManaDmgPct = 6, energyResPct = 8 }
		},
		[15] = {
			power = "Pulso de Choque",
			desc = "[Passivo] +2 Distance, +8% Res. Energia | [Ao acertar Energia/Físico: 12% chance] Raio em até 2 monstros (2 SQMs) por 70 Energia (Recarga: 1.6s)",
			stats = { distance = 2, energyResPct = 8, chainShockChance = 12, chainShockDmg = 70 }
		}
	},
	[2136] = { -- Demonbone Amulet
		[12] = {
			power = "Osso Demoníaco",
			desc = "[Passivo] +2 ML, +3% Life Leech, +5% Dano Death",
			stats = { ml = 2, lifeLeech = 3, deathPct = 5 }
		},
		[17] = {
			power = "Colar de Osso",
			desc = "[Passivo] +2 Melee (Sword/Axe/Club), +3% Life Leech, +5% Dano em alvo <=40% HP",
			stats = { melee = 2, lifeLeech = 3, executePct = 5 }
		}
	},
	[24717] = { -- Enchanted Werewolf Amulet
		[16] = {
			power = "Amuleto Lupino",
			desc = "[Passivo] +180 Max HP, +6% Res. Física | [Alvo <=1 SQM] +5% Dano",
			stats = { maxHp = 180, closeRangePct = 5, physResPct = 6 }
		},
		[17] = {
			power = "Frenesi do Lobisomem",
			desc = "[Passivo] +2 Melee (Sword/Axe/Club), +15 Velocidade | [Ao acertar Físico: 12% chance] Sangramento de 70/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { melee = 2, speed = 15, bleedChance = 12, bleedDmg = 70 }
		}
	},
	[24851] = { -- Onyx Pendant
		[12] = {
			power = "Pingente de Ônix",
			desc = "[Passivo] +2 ML, +5% Dano Death, +7% Res. Death",
			stats = { ml = 2, deathPct = 5, deathResPct = 7 }
		},
		[14] = {
			power = "Ônix Gélido",
			desc = "[Passivo] +1 ML, +3% Chance Crítica, +7% Res. Death",
			stats = { ml = 1, critChance = 3, deathResPct = 7 }
		}
	},
	[23541] = { -- Gearwheel Chain
		[11] = {
			power = "Corrente Mecânica",
			desc = "[Passivo] +12 Velocidade, +12% Cura/Mana de Poções | [Ao usar poção] +130 Mana (Recarga: 8s)",
			stats = { speed = 12, potionAmpPct = 12, potionExtraMana = 130 }
		},
		[16] = {
			power = "Engrenagem Protetora",
			desc = "[Passivo] +8% Pen. Armadura, +12% Cura/Mana de Poções | [Ao usar poção] +180 HP (Recarga: 8s)",
			stats = { armorPenPct = 8, potionAmpPct = 12, potionExtraHp = 180 }
		}
	},
	[21691] = { -- Shrunken Head Necklace
		[12] = {
			power = "Colar Ritualístico",
			desc = "[Passivo] +1 ML, +15 Velocidade | [Ao acertar Death/Energia/Físico: 14% chance] Maldição de 65/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { ml = 1, speed = 15, curseChance = 14, curseDmg = 65 }
		},
		[13] = {
			power = "Talismã do Xamã",
			desc = "[Passivo] +1 ML, +16 Velocidade, +7% Dano em alvo com DoT | [Ao usar poção] limpa 1 debuff (DoT/Slow) (Recarga: 8s)",
			stats = { ml = 1, speed = 16, dotAmpPct = 7, potionCleanse = true }
		}
	},
	[12424] = { -- Ornamented Brooch
		[11] = {
			power = "Broche Arcano",
			desc = "[Passivo] +2 ML, +14 Mana/s | [Mana >=70%] +7% Dano",
			stats = { ml = 2, manaRegen = 14, highManaDmgPct = 7 }
		},
		[18] = {
			power = "Broche Imperial",
			desc = "[Passivo] +2 Shielding, +160 Max HP, +6% Eficácia de Curas",
			stats = { shielding = 2, maxHp = 160, healAmpPct = 6 }
		}
	},
	[11393] = { -- Lucky Clover Amulet
		[13] = {
			power = "Trevo da Sorte",
			desc = "[Passivo] +4% Chance Crítica, +10% Cura/Mana de Poções, +3% Esquiva (Recarga global 1.2s)",
			stats = { critChance = 4, potionAmpPct = 10, dodgePct = 3 }
		},
		[14] = {
			power = "Trevo Glacial",
			desc = "[Passivo] +4% Chance Crítica, +3% Esquiva (Recarga global 1.2s) | [Alvo >=4 SQMs] +5% Dano",
			stats = { critChance = 4, dodgePct = 3, sniperPct = 5 }
		}
	},
	[11374] = { -- Beetle Necklace
		[13] = {
			power = "Colar Escaravelho",
			desc = "[Passivo] +16 Velocidade, +4% Dano Terra | [Ao acertar Terra/Físico: 12% chance] Veneno de 60/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { speed = 16, earthPct = 4, poisonChance = 12, poisonDmg = 60 }
		},
		[14] = {
			power = "Escaravelho Veloz",
			desc = "[Passivo] +18 Velocidade, +6% Dano em alvo com Slow, +3% Esquiva (Recarga global 1.2s)",
			stats = { speed = 18, ccAmpPct = 6, dodgePct = 3 }
		}
	},
	[11329] = { -- Wailing Widow's Necklace
		[12] = {
			power = "Colar da Viúva",
			desc = "[Passivo] +1 ML, +5% Dano Death, 2% do dano Death/Energia em Mana (50% PvP) | [Ao abater monstro] +110 Mana (Recarga: 1.5s)",
			stats = { ml = 1, siphonManaPct = 2, deathPct = 5, killHealMana = 110 }
		},
		[14] = {
			power = "Lamento Sombrio",
			desc = "[Passivo] +1 ML, +7% Res. Death | [Ao acertar Gelo/Físico: 12% chance] Slow de -26% por 2.6s (Recarga: 1.8s)",
			stats = { ml = 1, deathResPct = 7, frostSlowChance = 12, frostSlowPct = 26 }
		}
	},
	[2133] = { -- Ruby Necklace
		[11] = {
			power = "Colar de Rubi",
			desc = "[Passivo] +2 ML, +7% Dano Crítico, +5% Dano Fogo",
			stats = { ml = 2, critDamage = 7, firePct = 5 }
		}
	},
	[2138] = { -- Sapphire Amulet
		[12] = {
			power = "Amuleto de Safira",
			desc = "[Passivo] +1 ML, +200 Max Mana, +18 Mana/s",
			stats = { ml = 1, maxMana = 200, manaRegen = 18 }
		},
		[14] = {
			power = "Safira Glacial",
			desc = "[Passivo] +2 ML, +5% Dano Gelo | [Mana >=70%] +6% Dano",
			stats = { ml = 2, icePct = 5, highManaDmgPct = 6 }
		}
	},
	[2131] = { -- Star Amulet
		[11] = {
			power = "Amuleto Estelar",
			desc = "[Passivo] +1 ML, +3% Chance Crítica, +5% Dano Energia",
			stats = { ml = 1, critChance = 3, energyPct = 5 }
		},
		[15] = {
			power = "Estrela Guia",
			desc = "[Passivo] +2 Distance, +5% Dano Holy | [Alvo >=4 SQMs] +6% Dano",
			stats = { distance = 2, holyPct = 5, sniperPct = 6 }
		}
	},
	[2199] = { -- Garlic Necklace
		[13] = {
			power = "Colar Protetor",
			desc = "[Passivo] +6% Eficácia de Curas, +8% Res. Death | [Ao usar poção] limpa 1 debuff (DoT/Slow) (Recarga: 8s)",
			stats = { healAmpPct = 6, deathResPct = 8, potionCleanse = true }
		}
	},
	[2201] = { -- Dragon Necklace
		[11] = {
			power = "Colar do Dragão",
			desc = "[Passivo] +4% Dano Fogo, +8% Res. Fogo | [Ao acertar Fogo/Físico: 12% chance] Queimadura de 60/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { firePct = 4, fireResPct = 8, burnChance = 12, burnDmg = 60 }
		}
	},
	[2125] = { -- Crystal Necklace
		[11] = {
			power = "Colar de Cristal",
			desc = "[Passivo] +1 ML, +5% Dano Energia | [Mana >=70%] +6% Dano",
			stats = { ml = 1, energyPct = 5, highManaDmgPct = 6 }
		}
	},
	[2130] = { -- Golden Amulet
		[13] = {
			power = "Amuleto Dourado",
			desc = "[Passivo] +1 ML, +10% Cura/Mana de Poções, +7% Eficácia de Curas",
			stats = { ml = 1, potionAmpPct = 10, healAmpPct = 7 }
		},
		[14] = {
			power = "Medalhão Áureo",
			desc = "[Passivo] +1 ML, +3% Chance Crítica | [Mana >=70%] +6% Dano",
			stats = { ml = 1, critChance = 3, highManaDmgPct = 6 }
		}
	},
	[2132] = { -- Silver Necklace
		[12] = {
			power = "Corrente de Prata",
			desc = "[Passivo] +1 ML, +6% Res. Death | [Sob Utamo Vita] -7% Dano Recebido",
			stats = { ml = 1, manaShieldEffPct = 7, deathResPct = 6 }
		},
		[13] = {
			power = "Colar Argênteo",
			desc = "[Passivo] +1 ML, +6% Eficácia de Curas, +7% Res. Terra",
			stats = { ml = 1, healAmpPct = 6, earthResPct = 7 }
		}
	},
	[2135] = { -- Scarab Amulet
		[12] = {
			power = "Amuleto do Escaravelho",
			desc = "[Passivo] +1 ML, +5% Dano Death | [Ao acertar Death/Energia/Físico: 12% chance] Maldição de 60/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { ml = 1, deathPct = 5, curseChance = 12, curseDmg = 60 }
		},
		[13] = {
			power = "Escaravelho das Areias",
			desc = "[Passivo] +1 ML, +5% Dano Terra | [Ao acertar Terra/Físico: 12% chance] Veneno de 60/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { ml = 1, earthPct = 5, poisonChance = 12, poisonDmg = 60 }
		}
	},
	[2142] = { -- Ancient Amulet
		[12] = {
			power = "Talismã Antigo",
			desc = "[Passivo] +2 ML, +1 Soul/12s fora de PZ, 2% do dano Death/Energia em Mana (50% PvP)",
			stats = { ml = 2, soulRegen = 1, siphonManaPct = 2 }
		},
		[14] = {
			power = "Relíquia Antiga",
			desc = "[Passivo] +2 ML, +16 Mana/s | [Alvo >=4 SQMs] +5% Dano",
			stats = { ml = 2, manaRegen = 16, sniperPct = 5 }
		}
	},
	[2161] = { -- Strange Talisman
		[11] = {
			power = "Talismã Estranho",
			desc = "[Passivo] +1 ML, +5% Dano Energia, +8% Res. Energia",
			stats = { ml = 1, energyPct = 5, energyResPct = 8 }
		},
		[13] = {
			power = "Amuleto Voltaico",
			desc = "[Passivo] +1 ML, +16 Mana/s, +8% Res. Energia",
			stats = { ml = 1, manaRegen = 16, energyResPct = 8 }
		}
	},
	-- === MOCHILAS ===
	[18394] = { -- Crystal Backpack
		[11] = {
			power = "Alforje de Alquimia",
			desc = "[Passivo] -22% Peso na Backpack, +10% Cura/Mana de Poções | [Ao usar poção] +7% Dano fora de PZ (4s) (Recarga: 8s)",
			stats = { bagWeightReductionPct = 22, potionAmpPct = 10, potionFuryPct = 7 }
		},
		[14] = {
			power = "Bolsa Cristalina",
			desc = "[Passivo] -22% Peso na Backpack, +10% Cura/Mana de Poções | [Ao usar poção] +140 Mana (Recarga: 8s)",
			stats = { bagWeightReductionPct = 22, potionAmpPct = 10, potionExtraMana = 140 }
		}
	},
	[10521] = { -- Moon Backpack
		[12] = {
			power = "Alforje Lunar",
			desc = "[Passivo] +18 Mana/s, -24% Peso na Backpack | [Ao abater monstro] +130 Mana (Recarga: 1.5s) | [Ao abater monstro: 30% chance] +1 Soul (Recarga: 12s)",
			stats = { manaRegen = 18, bagWeightReductionPct = 24, killHealMana = 130, killSoulChance = 30 }
		},
		[13] = {
			power = "Mochila da Maré Viva",
			desc = "[Passivo] +12 Mana/s, -16% Peso na Backpack, +6% Eficácia de Curas",
			stats = { manaRegen = 12, bagWeightReductionPct = 16, healAmpPct = 6 }
		},
		[14] = {
			power = "Bolsa do Plenilúnio",
			desc = "[Passivo] +16 Mana/s, -24% Peso na Backpack | [Cap livre >=500 oz] +14 Velocidade",
			stats = { manaRegen = 16, bagWeightReductionPct = 24, capSpeedThreshold = 500, capSpeedBonus = 14 }
		}
	},
	[2365] = { -- Backpack of Holding
		[13] = {
			power = "Espaço Dimensional",
			desc = "[Passivo] +180 Max Mana, -30% Peso na Backpack, +12% Cura/Mana de Poções",
			stats = { maxMana = 180, bagWeightReductionPct = 30, potionAmpPct = 12 }
		},
		[16] = {
			power = "Bolsa de Provisões",
			desc = "[Passivo] -30% Peso na Backpack, +12% Cura/Mana de Poções | [Ao usar poção] +220 HP, limpa 1 debuff (DoT/Slow) (Recarga: 8s)",
			stats = { bagWeightReductionPct = 30, potionAmpPct = 12, potionExtraHp = 220, potionCleanse = true }
		}
	},
	[10518] = { -- Demon Backpack
		[17] = {
			power = "Mochila de Campanha",
			desc = "[Passivo] -26% Peso na Backpack, +10% Cura/Mana de Poções | [Ao abater monstro] +220 HP, +20 Velocidade (3s) (Recarga: 1.5s)",
			stats = { bagWeightReductionPct = 26, potionAmpPct = 10, killHealHp = 220, killHasteSpeed = 20 }
		},
		[18] = {
			power = "Mochila de Suprimentos",
			desc = "[Passivo] +25 HP/s, -26% Peso na Backpack | [Ao usar poção] Barreira de 6% Max HP fora de PZ (máx. 750, dura 4.5s) (Recarga: 8s)",
			stats = { hpRegen = 25, bagWeightReductionPct = 26, potionBarrierPct = 6 }
		}
	},
	[26181] = { -- Energetic Backpack
		[12] = {
			power = "Condutor Portátil",
			desc = "[Passivo] +20 Mana/s, -26% Peso na Backpack | [Ao usar poção] +22 Velocidade (3.5s) (Recarga: 8s)",
			stats = { manaRegen = 20, bagWeightReductionPct = 26, potionSpeed = 22 }
		},
		[15] = {
			power = "Alforje Cinético",
			desc = "[Passivo] +12 Velocidade, -26% Peso na Backpack | [Cap livre >=700 oz] +14 Velocidade e +2% Esquiva",
			stats = { speed = 12, bagWeightReductionPct = 26, capSpeedThreshold = 700, capSpeedBonus = 14, capDodgeBonus = 2 }
		}
	},
	[33318] = { -- Book Backpack
		[11] = {
			power = "Biblioteca Portátil",
			desc = "[Passivo] +1 ML, +15 Mana/s, +1 Soul/12s fora de PZ, -25% Peso na Backpack",
			stats = { ml = 1, manaRegen = 15, soulRegen = 1, bagWeightReductionPct = 25 }
		},
		[14] = {
			power = "Tomo de Viagem",
			desc = "[Passivo] -25% Peso na Backpack, +12% Cura/Mana de Poções | [Ao usar poção] limpa 1 debuff (DoT/Slow) (Recarga: 8s)",
			stats = { bagWeightReductionPct = 25, potionAmpPct = 12, potionCleanse = true }
		}
	},
	[27061] = { -- Pillow Backpack
		[13] = {
			power = "Descanso Portátil",
			desc = "[Passivo] +18 Mana/s, -24% Peso na Backpack, +6% Eficácia de Curas | [Ao usar poção] +180 HP (Recarga: 8s)",
			stats = { manaRegen = 18, bagWeightReductionPct = 24, healAmpPct = 6, potionExtraHp = 180 }
		},
		[18] = {
			power = "Alívio de Batalha",
			desc = "[Passivo] +28 HP/s, -24% Peso na Backpack | [Ao usar poção] +260 HP, limpa 1 debuff (DoT/Slow) (Recarga: 8s)",
			stats = { hpRegen = 28, bagWeightReductionPct = 24, potionExtraHp = 260, potionCleanse = true }
		}
	},
	[29080] = { -- Blossom Bag
		[13] = {
			power = "Bolsa Botânica",
			desc = "[Passivo] -26% Peso na Backpack, +14% Cura/Mana de Poções | [Ao usar poção] +180 HP, +130 Mana (Recarga: 8s)",
			stats = { bagWeightReductionPct = 26, potionAmpPct = 14, potionExtraHp = 180, potionExtraMana = 130 }
		},
		[15] = {
			power = "Bolsa de Ervas",
			desc = "[Passivo] -26% Peso na Backpack, +12% Cura/Mana de Poções | [Ao abater monstro] +100 Mana, +22 Velocidade (3s) (Recarga: 1.5s)",
			stats = { bagWeightReductionPct = 26, potionAmpPct = 12, killHealMana = 100, killHasteSpeed = 22 }
		}
	},
	[10522] = { -- Crown Backpack
		[15] = {
			power = "Mochila da Coroa",
			desc = "[Passivo] -24% Peso na Backpack, +15% Cura/Mana de Poções | [Ao usar poção] limpa 1 debuff (DoT/Slow) (Recarga: 8s)",
			stats = { bagWeightReductionPct = 24, potionAmpPct = 15, potionCleanse = true }
		},
		[18] = {
			power = "Provisão Real",
			desc = "[Passivo] -24% Peso na Backpack, +15% Cura/Mana de Poções | [Ao usar poção] +120 HP, Barreira de 5% Max HP fora de PZ (máx. 750, dura 4.5s) (Recarga: 8s)",
			stats = { bagWeightReductionPct = 24, potionAmpPct = 15, potionExtraHp = 120, potionBarrierPct = 5 }
		}
	},
	[5801] = { -- Jewelled Backpack
		[11] = {
			power = "Mochila Cravejada",
			desc = "[Passivo] +1 ML, -26% Peso na Backpack | [Ao usar poção] +140 Mana (Recarga: 8s)",
			stats = { ml = 1, bagWeightReductionPct = 26, potionExtraMana = 140 }
		},
		[12] = {
			power = "Cofre de Gemas",
			desc = "[Passivo] +200 Max Mana, -26% Peso na Backpack, +12% Cura/Mana de Poções",
			stats = { maxMana = 200, bagWeightReductionPct = 26, potionAmpPct = 12 }
		},
		[15] = {
			power = "Alforje Real",
			desc = "[Passivo] -26% Peso na Backpack, +12% Cura/Mana de Poções | [Ao usar poção] +7% Dano fora de PZ (4s) (Recarga: 8s)",
			stats = { bagWeightReductionPct = 26, potionAmpPct = 12, potionFuryPct = 7 }
		}
	},
	[11243] = { -- Dragon Backpack
		[11] = {
			power = "Alforje Dracônico",
			desc = "[Passivo] -24% Peso na Backpack, +4% Dano Fogo, +6% Res. Fogo",
			stats = { bagWeightReductionPct = 24, firePct = 4, fireResPct = 6 }
		},
		[17] = {
			power = "Mochila do Dragão",
			desc = "[Passivo] +160 Max HP, -24% Peso na Backpack | [Ao usar poção] +8% Dano fora de PZ (4s) (Recarga: 8s)",
			stats = { maxHp = 160, bagWeightReductionPct = 24, potionFuryPct = 8 }
		}
	},
	[9774] = { -- Brocade Backpack
		[11] = {
			power = "Broca de Seda",
			desc = "[Passivo] +16 Mana/s, -22% Peso na Backpack | [Ao usar poção] +120 Mana (Recarga: 8s)",
			stats = { manaRegen = 16, bagWeightReductionPct = 22, potionExtraMana = 120 }
		},
		[13] = {
			power = "Mochila Bordada",
			desc = "[Passivo] -22% Peso na Backpack, +5% Eficácia de Curas | [Ao usar poção] +180 HP (Recarga: 8s)",
			stats = { bagWeightReductionPct = 22, healAmpPct = 5, potionExtraHp = 180 }
		},
		[14] = {
			power = "Saco Nobre",
			desc = "[Passivo] +14 Velocidade, -22% Peso na Backpack | [Ao usar poção] +120 Mana (Recarga: 8s)",
			stats = { speed = 14, bagWeightReductionPct = 22, potionExtraMana = 120 }
		}
	},
	[15645] = { -- Deepling Backpack
		[13] = {
			power = "Bolsa das Profundezas",
			desc = "[Passivo] +16 Mana/s, -25% Peso na Backpack, +6% Res. Gelo",
			stats = { manaRegen = 16, bagWeightReductionPct = 25, iceResPct = 6 }
		},
		[14] = {
			power = "Mochila Abissal",
			desc = "[Passivo] -25% Peso na Backpack, +12% Cura/Mana de Poções, +4% Dano Gelo",
			stats = { bagWeightReductionPct = 25, potionAmpPct = 12, icePct = 4 }
		},
		[16] = {
			power = "Alforje Marinho",
			desc = "[Passivo] +160 Max HP, -25% Peso na Backpack | [Ao usar poção] Barreira de 5% Max HP fora de PZ (máx. 750, dura 4.5s) (Recarga: 8s)",
			stats = { maxHp = 160, bagWeightReductionPct = 25, potionBarrierPct = 5 }
		}
	},
	[23666] = { -- Glooth Backpack
		[11] = {
			power = "Destilaria Portátil",
			desc = "[Passivo] -25% Peso na Backpack, +14% Cura/Mana de Poções | [Ao usar poção] +140 Mana (Recarga: 8s)",
			stats = { bagWeightReductionPct = 25, potionAmpPct = 14, potionExtraMana = 140 }
		},
		[12] = {
			power = "Tanque de Glooth",
			desc = "[Passivo] -25% Peso na Backpack, +14% Cura/Mana de Poções | [Ao usar poção] limpa 1 debuff (DoT/Slow) (Recarga: 8s)",
			stats = { bagWeightReductionPct = 25, potionAmpPct = 14, potionCleanse = true }
		},
		[16] = {
			power = "Mochila Bioquímica",
			desc = "[Passivo] -25% Peso na Backpack, +14% Cura/Mana de Poções | [Ao usar poção] +220 HP (Recarga: 8s)",
			stats = { bagWeightReductionPct = 25, potionAmpPct = 14, potionExtraHp = 220 }
		}
	},
	[18393] = { -- Mushroom Backpack
		[13] = {
			power = "Bolsa de Esporos",
			desc = "[Passivo] -24% Peso na Backpack, +4% Dano Terra | [Ao usar poção] limpa 1 debuff (DoT/Slow) (Recarga: 8s)",
			stats = { bagWeightReductionPct = 24, earthPct = 4, potionCleanse = true }
		},
		[14] = {
			power = "Mochila Fúngica",
			desc = "[Passivo] -24% Peso na Backpack, +7% Res. Terra | [Ao usar poção] +130 Mana (Recarga: 8s)",
			stats = { bagWeightReductionPct = 24, earthResPct = 7, potionExtraMana = 130 }
		}
	},
	[21475] = { -- Pannier Backpack
		[11] = {
			power = "Alforje de Viagem",
			desc = "[Passivo] -26% Peso na Backpack | [Cap livre >=550 oz] +14 Velocidade",
			stats = { bagWeightReductionPct = 26, capSpeedThreshold = 550, capSpeedBonus = 14 }
		},
		[12] = {
			power = "Carga Eficiente",
			desc = "[Passivo] +14 Velocidade, -26% Peso na Backpack | [Ao abater monstro] +110 Mana (Recarga: 1.5s)",
			stats = { speed = 14, bagWeightReductionPct = 26, killHealMana = 110 }
		},
		[15] = {
			power = "Alforje do Batedor",
			desc = "[Passivo] +14 Velocidade, -26% Peso na Backpack | [Ao usar poção] +20 Velocidade (3.5s) (Recarga: 8s)",
			stats = { speed = 14, bagWeightReductionPct = 26, potionSpeed = 20 }
		}
	},
	[24740] = { -- Wolf Backpack
		[16] = {
			power = "Mochila da Alcateia",
			desc = "[Passivo] +160 Max HP, -24% Peso na Backpack | [Ao abater monstro] +160 HP (Recarga: 1.5s)",
			stats = { maxHp = 160, bagWeightReductionPct = 24, killHealHp = 160 }
		},
		[17] = {
			power = "Mochila Lupina",
			desc = "[Passivo] +14 Velocidade, -24% Peso na Backpack | [Ao abater monstro] +190 HP (Recarga: 1.5s)",
			stats = { speed = 14, bagWeightReductionPct = 24, killHealHp = 190 }
		}
	},
	[11119] = { -- Heart Backpack
		[12] = {
			power = "Mochila Pulsante",
			desc = "[Passivo] +20 HP/s, +15 Mana/s, -22% Peso na Backpack",
			stats = { hpRegen = 20, manaRegen = 15, bagWeightReductionPct = 22 }
		},
		[13] = {
			power = "Coração Silvestre",
			desc = "[Passivo] +22 HP/s, -22% Peso na Backpack, +6% Eficácia de Curas",
			stats = { hpRegen = 22, bagWeightReductionPct = 22, healAmpPct = 6 }
		}
	},
	[5926] = { -- Pirate Backpack
		[11] = {
			power = "Saco do Corsário",
			desc = "[Passivo] +15 Velocidade, -22% Peso na Backpack | [Ao abater monstro] +100 Mana (Recarga: 1.5s)",
			stats = { speed = 15, bagWeightReductionPct = 22, killHealMana = 100 }
		},
		[14] = {
			power = "Bolsa do Navegador",
			desc = "[Passivo] +15 Velocidade, -22% Peso na Backpack, +3% Esquiva (Recarga global 1.2s)",
			stats = { speed = 15, bagWeightReductionPct = 22, dodgePct = 3 }
		}
	},
	[11241] = { -- Expedition Backpack
		[12] = {
			power = "Mochila de Expedição",
			desc = "[Passivo] +16 Mana/s, +12 Velocidade, -24% Peso na Backpack",
			stats = { manaRegen = 16, speed = 12, bagWeightReductionPct = 24 }
		},
		[13] = {
			power = "Mochila Exploradora",
			desc = "[Passivo] -24% Peso na Backpack | [Cap livre >=500 oz] +12 Velocidade",
			stats = { bagWeightReductionPct = 24, capSpeedThreshold = 500, capSpeedBonus = 12 }
		},
		[14] = {
			power = "Carga Boreal",
			desc = "[Passivo] -24% Peso na Backpack | [Cap livre >=500 oz] +12 Velocidade e +2% Esquiva",
			stats = { bagWeightReductionPct = 24, capSpeedThreshold = 500, capSpeedBonus = 12, capDodgeBonus = 2 }
		}
	},
	-- === EXTRAS ===
	[29213] = { -- Shining Sun Catcher
		[11] = {
			power = "Prisma Solar",
			desc = "[Passivo] +5% Dano Fogo, +5% Res. Fogo | [Ao acertar] +1 carga (máx. 4, dura 6.5s, mín. 0.8s/carga); na 4ª explode Fogo 3x3 (115 + 1.5x ML no alvo; 75% em até 3 monstros adjacentes; 50% PvP) (Recarga: 4.8s)",
			stats = { firePct = 5, fireResPct = 5 },
			mechanics = {
				{ kind = "charge", id = "i29213_v11_chg", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 4800, climaxType = "area_burst", baseDmg = 115, scaleStat = "ml", scaleMult = 1.5, dmgType = COMBAT_FIREDAMAGE, effect = CONST_ME_FIREAREA }
			}
		},
		[15] = {
			power = "Prisma Radiante",
			desc = "[Passivo] +4% Dano extra Holy em golpe Físico puro (50% PvP), +3% Esquiva (Recarga global 1.2s) | [Ao acertar] Marca Sagrada (+8% dano Holy/Físico no alvo, dura 4s; Recarga: 3.5s)",
			stats = { holyProcPct = 4, dodgePct = 3 },
			mechanics = {
				{ kind = "elemental_mark", id = "i29213_v15_mrk", markKind = "holy", bonusPct = 8, durationSec = 4, icdMs = 3500, effect = CONST_ME_HOLYDAMAGE }
			}
		}
	},
	[29212] = { -- Gleaming Starlight Vial
		[12] = {
			power = "Frasco Estelar",
			desc = "[Passivo] +4% Dano Death | [Sob Utamo Vita] -8% Dano Recebido | [Ao sofrer golpe] +1 carga (máx. 3, dura 6.5s, mín. 0.8s/carga); na 3ª restaura 5% Max Mana (mín. 40) (Recarga: 5.5s)",
			stats = { deathPct = 4, manaShieldEffPct = 8 },
			mechanics = {
				{ kind = "charge", id = "i29212_v12_chg", trigger = "hurt", maxStacks = 3, stackIcdMs = 850, durationMs = 6500, climaxIcdMs = 5500, climaxType = "mana_surge", manaPct = 5, effect = CONST_ME_MAGIC_BLUE }
			}
		},
		[14] = {
			power = "Frasco Boreal",
			desc = "[Passivo] +16 Mana/s, +5% Dano Gelo | [Ao atacar] Restaura +45 Mana (Recarga: 2.2s)",
			stats = { manaRegen = 16, icePct = 5 },
			mechanics = {
				{ kind = "mana_refund", id = "i29212_v14_mrf", trigger = "attack", refundMana = 45, icdMs = 2200, effect = CONST_ME_MAGIC_BLUE }
			}
		}
	},
	[29211] = { -- Lit Moon Mirror
		[15] = {
			power = "Espelho do Plenilúnio",
			desc = "[Passivo] +15 Velocidade, +5% Dano Holy, +3% Esquiva (Recarga global 1.2s)",
			stats = { speed = 15, holyPct = 5, dodgePct = 3 }
		},
		[16] = {
			power = "Espelho Lunar",
			desc = "[Passivo] +3% Esquiva (Recarga global 1.2s) | [HP <=45%] -8% Dano Recebido | [Ao sofrer golpe Físico <=2 SQMs] Contra-golpe Holy (55 + 1.8x Shielding; 50% PvP; Recarga: 2.2s)",
			stats = { lowHpDefPct = 8, dodgePct = 3 },
			mechanics = {
				{ kind = "shield_counter", id = "i29211_v16_cnt", baseDmg = 55, scaleStat = "shielding", scaleMult = 1.8, icdMs = 2200, dmgType = COMBAT_HOLYDAMAGE, effect = CONST_ME_HOLYDAMAGE }
			}
		},
		[18] = {
			power = "Espelho Prateado",
			desc = "[Passivo] -3% Dano Recebido, 4% Reflexão Holy em Melee <=2 SQMs (teto 15% HP; 50% PvP) | [Ao sofrer golpe] +1 carga (máx. 3, dura 6.5s, mín. 0.8s/carga); na 3ª gera Barreira de 8% Max HP (máx. 750, dura 4.5s) (Recarga: 5.5s)",
			stats = { reductionPct = 3, reflectPct = 4 },
			mechanics = {
				{ kind = "charge", id = "i29211_v18_chg", trigger = "hurt", maxStacks = 3, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 5500, climaxType = "barrier", barrierPct = 8, effect = CONST_ME_HOLYDAMAGE }
			}
		}
	},
	[2361] = { -- Frozen Starlight
		[12] = {
			power = "Estrela do Éter",
			desc = "[Passivo] +1 ML, +18 Mana/s, +4% Dano Energia | [Ao atacar com Mana <=65%] Restaura +35 Mana (Recarga: 2.4s)",
			stats = { ml = 1, manaRegen = 18, energyPct = 4 },
			mechanics = {
				{ kind = "mana_refund", id = "i2361_v12_mrf", trigger = "attack", maxManaBelowPct = 65, refundMana = 35, icdMs = 2400, effect = CONST_ME_ENERGYHIT }
			}
		},
		[14] = {
			power = "Luz Estelar Glacial",
			desc = "[Passivo] +1 ML, +16 Mana/s, +5% Dano Gelo | [Mana >=70%] +6% Dano",
			stats = { ml = 1, manaRegen = 16, icePct = 5, highManaDmgPct = 6 }
		}
	},
	[21695] = { -- Sun Mirror
		[11] = {
			power = "Espelho Solar",
			desc = "[Passivo] +1 ML, +5% Dano Fogo, +5% Res. Fogo | [Ao acertar] Marca Solar (+7% dano Fogo no alvo, dura 4s; Recarga: 3.8s)",
			stats = { ml = 1, firePct = 5, fireResPct = 5 },
			mechanics = {
				{ kind = "elemental_mark", id = "i21695_v11_mrk", markKind = "fire", bonusPct = 7, durationSec = 4, icdMs = 3800, effect = CONST_ME_HITBYFIRE }
			}
		},
		[12] = {
			power = "Reflexo da Penumbra",
			desc = "[Passivo] +3% Esquiva (Recarga global 1.2s), +7% Res. Fogo | [Ao acertar Death/Energia/Físico: 10% chance] Maldição de 55/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { dodgePct = 3, fireResPct = 7, curseChance = 10, curseDmg = 55 }
		},
		[15] = {
			power = "Reflexo Dourado",
			desc = "[Passivo] +5% Dano extra Holy em golpe Físico puro (50% PvP), +6% Res. Holy | [Ao acertar] Pulso Vital em aliado ferido a 4 SQMs: cura 100 + 1.1x Distance (50% solo; Recarga: 4.5s)",
			stats = { holyProcPct = 5, holyResPct = 6 },
			mechanics = {
				{ kind = "ally_pulse", id = "i21695_v15_pls", trigger = "hit", healBase = 100, scaleStat = "distance", scaleMult = 1.1, soloFactor = 0.5, radius = 4, icdMs = 4500, effect = CONST_ME_HOLYAREA }
			}
		},
		[16] = {
			power = "Escudo de Espelho Solar",
			desc = "[Passivo] +150 Max HP, 3% Reflexão Holy em Melee <=2 SQMs (teto 15% HP; 50% PvP), +7% Res. Fogo",
			stats = { maxHp = 150, reflectPct = 3, fireResPct = 7 }
		}
	},
	[21699] = { -- Trapped Lightning
		[11] = {
			power = "Raio Engarrafado",
			desc = "[Passivo] +6% Dano Energia | [Ao acertar Energia/Físico: 14% chance] Raio em até 2 monstros (2 SQMs) por 75 Energia (Recarga: 1.6s)",
			stats = { energyPct = 6, chainShockChance = 14, chainShockDmg = 75 }
		},
		[12] = {
			power = "Relâmpago Preso",
			desc = "[Passivo] +5% Dano Energia, 2% do dano Death/Energia em Mana (50% PvP) | [Ao acertar Energia/Físico: 12% chance] Raio em até 2 monstros (2 SQMs) por 70 Energia (Recarga: 1.6s)",
			stats = { siphonManaPct = 2, energyPct = 5, chainShockChance = 12, chainShockDmg = 70 }
		},
		[13] = {
			power = "Tempestade Enraizada",
			desc = "[Passivo] +4% Dano Energia, +6% Dano em alvo com DoT | [Ao acertar Energia/Físico: 12% chance] Raio em até 2 monstros (2 SQMs) por 65 Energia (Recarga: 1.6s)",
			stats = { energyPct = 4, dotAmpPct = 6, chainShockChance = 12, chainShockDmg = 65 }
		},
		[15] = {
			power = "Descarga Celestial",
			desc = "[Passivo] +5% Dano Energia | [Ao acertar Energia/Físico: 12% chance] Raio em até 2 monstros (2 SQMs) por 70 Energia (Recarga: 1.6s)",
			stats = { energyPct = 5, chainShockChance = 12, chainShockDmg = 70 }
		}
	},
	[21703] = { -- Eye of the Storm
		[11] = {
			power = "Olho da Tormenta",
			desc = "[Passivo] +1 ML, +3% Chance Crítica, +5% Dano Energia",
			stats = { ml = 1, critChance = 3, energyPct = 5 }
		},
		[14] = {
			power = "Centro do Ciclone",
			desc = "[Passivo] +1 ML, +15 Velocidade, +4% Dano Gelo, +3% Esquiva (Recarga global 1.2s)",
			stats = { ml = 1, speed = 15, icePct = 4, dodgePct = 3 }
		}
	},
	[22645] = { -- Snow Globe
		[13] = {
			power = "Globo Invernal",
			desc = "[Passivo] +14 Mana/s, +5% Eficácia de Curas, +7% Res. Gelo",
			stats = { manaRegen = 14, healAmpPct = 5, iceResPct = 7 }
		},
		[14] = {
			power = "Globo de Neve",
			desc = "[Passivo] +1 ML, +5% Dano Gelo | [Ao acertar Gelo/Físico: 14% chance] Slow de -28% por 2.6s (Recarga: 1.8s)",
			stats = { ml = 1, icePct = 5, frostSlowChance = 14, frostSlowPct = 28 }
		},
		[16] = {
			power = "Esfera Congelante",
			desc = "[Passivo] +8% Res. Gelo | [Melee <=1 SQM] -5% Dano Recebido | [Ao acertar Gelo/Físico: 12% chance] Slow de -26% por 2.6s (Recarga: 1.8s)",
			stats = { boxDefPct = 5, iceResPct = 8, frostSlowChance = 12, frostSlowPct = 26 }
		}
	},
	[18391] = { -- Glowing Mushroom
		[13] = {
			power = "Cogumelo Brilhante",
			desc = "[Passivo] +1 ML, +5% Dano Terra | [Ao acertar Terra/Físico: 14% chance] Veneno de 60/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { ml = 1, earthPct = 5, poisonChance = 14, poisonDmg = 60 }
		},
		[14] = {
			power = "Esporo Luminoso",
			desc = "[Passivo] +16 Mana/s, +6% Res. Terra | [Ao usar poção] +120 Mana (Recarga: 8s)",
			stats = { manaRegen = 16, earthResPct = 6, potionExtraMana = 120 }
		}
	},
	[12651] = { -- Black Jade Cobra
		[13] = {
			power = "Cobra de Jade",
			desc = "[Passivo] +5% Dano Terra, +7% Dano em alvo com DoT | [Ao acertar Terra/Físico: 14% chance] Veneno de 65/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { earthPct = 5, dotAmpPct = 7, poisonChance = 14, poisonDmg = 65 }
		},
		[14] = {
			power = "Jade Congelante",
			desc = "[Passivo] +4% Dano Gelo, +7% Dano em alvo com DoT, +7% Dano em alvo com Slow",
			stats = { icePct = 4, dotAmpPct = 7, ccAmpPct = 7 }
		},
		[16] = {
			power = "Presa de Jade",
			desc = "[Passivo] +7% Pen. Armadura | [Ao acertar Terra/Físico: 14% chance] Veneno de 60/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { armorPenPct = 7, poisonChance = 14, poisonDmg = 60 }
		}
	},
	[9969] = { -- Black Skull
		[12] = {
			power = "Crânio Negro",
			desc = "[Passivo] +5% Dano Death, +5% Dano em alvo <=40% HP | [Ao acertar Death/Energia/Físico: 12% chance] Maldição de 65/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { deathPct = 5, executePct = 5, curseChance = 12, curseDmg = 65 }
		},
		[17] = {
			power = "Crânio Sangrento",
			desc = "[Passivo] +5% Dano em alvo <=40% HP | [Ao acertar Físico: 12% chance] Sangramento de 65/s por 3s (50% PvP; Recarga: 1.6s) | [Ao abater monstro] +150 HP (Recarga: 1.5s)",
			stats = { executePct = 5, bleedChance = 12, bleedDmg = 65, killHealHp = 150 }
		}
	},
	[12635] = { -- Souleater Trophy
		[12] = {
			power = "Devorador de Almas",
			desc = "[Passivo] +1 Soul/12s fora de PZ, 3% do dano Death/Energia em Mana (50% PvP) | [Ao abater monstro: 35% chance] +1 Soul (Recarga: 12s)",
			stats = { soulRegen = 1, siphonManaPct = 3, killSoulChance = 35 }
		},
		[13] = {
			power = "Troféu Espiritual",
			desc = "[Passivo] +1 Soul/12s fora de PZ, +5% Eficácia de Curas | [Ao abater monstro] +130 Mana (Recarga: 1.5s)",
			stats = { soulRegen = 1, healAmpPct = 5, killHealMana = 130 }
		}
	},
	[9742] = { -- Charged Ghost Charm
		[12] = {
			power = "Amuleto Espectral",
			desc = "[Passivo] +4% Esquiva (Recarga global 1.2s) | [Sob Utamo Vita] -7% Dano Recebido",
			stats = { manaShieldEffPct = 7, dodgePct = 4 }
		},
		[14] = {
			power = "Encanto Fantasma",
			desc = "[Passivo] +15 Velocidade, +4% Esquiva (Recarga global 1.2s) | [Alvo >=4 SQMs] +5% Dano",
			stats = { speed = 15, dodgePct = 4, sniperPct = 5 }
		},
		[16] = {
			power = "Talismã Espectral",
			desc = "[Passivo] +4% Esquiva (Recarga global 1.2s), +6% Res. Death | [HP <=45%] -7% Dano Recebido",
			stats = { lowHpDefPct = 7, dodgePct = 4, deathResPct = 6 }
		}
	},
	[21705] = { -- Glass of Goo
		[12] = {
			power = "Frasco Viscoso",
			desc = "[Passivo] +12% Cura/Mana de Poções | [Ao acertar Death/Energia/Físico: 12% chance] Maldição de 60/s por 3s (50% PvP; Recarga: 1.6s) | [Ao usar poção] +140 Mana (Recarga: 8s)",
			stats = { potionAmpPct = 12, curseChance = 12, curseDmg = 60, potionExtraMana = 140 }
		},
		[13] = {
			power = "Frasco de Gosma",
			desc = "[Passivo] +12% Cura/Mana de Poções | [Ao acertar Terra/Físico: 12% chance] Veneno de 60/s por 3s (50% PvP; Recarga: 1.6s) | [Ao usar poção] +180 HP (Recarga: 8s)",
			stats = { potionAmpPct = 12, poisonChance = 12, poisonDmg = 60, potionExtraHp = 180 }
		}
	},
	[2162] = { -- Magic Light Wand
		[11] = {
			power = "Varinha de Luz",
			desc = "[Passivo] +1 ML, +14 Mana/s | [Mana >=70%] +6% Dano",
			stats = { ml = 1, manaRegen = 14, highManaDmgPct = 6 }
		},
		[13] = {
			power = "Facho Arcano",
			desc = "[Passivo] +1 ML, +14 Mana/s, +6% Eficácia de Curas",
			stats = { ml = 1, manaRegen = 14, healAmpPct = 6 }
		}
	},
	[9956] = { -- Magical Torch
		[11] = {
			power = "Tocha Mágica",
			desc = "[Passivo] +5% Dano Fogo | [Ao acertar Fogo/Físico: 14% chance] Queimadura de 65/s por 3s (50% PvP; Recarga: 1.6s)",
			stats = { firePct = 5, burnChance = 14, burnDmg = 65 }
		},
		[13] = {
			power = "Tocha Viva",
			desc = "[Passivo] +14 Mana/s, +6% Eficácia de Curas, +7% Res. Fogo",
			stats = { manaRegen = 14, healAmpPct = 6, fireResPct = 7 }
		}
	},
	[18388] = { -- Crystal Lamp
		[11] = {
			power = "Lanterna Cristalina",
			desc = "[Passivo] +1 ML, +5% Dano Energia | [Mana >=70%] +5% Dano",
			stats = { ml = 1, energyPct = 5, highManaDmgPct = 5 }
		},
		[14] = {
			power = "Luz Cristalina",
			desc = "[Passivo] +1 ML, +14 Mana/s, +5% Dano Gelo",
			stats = { ml = 1, manaRegen = 14, icePct = 5 }
		}
	},
	[23588] = { -- Green Light
		[13] = {
			power = "Luz Esmeralda",
			desc = "[Passivo] +1 ML, +6% Eficácia de Curas, +5% Dano Terra",
			stats = { ml = 1, healAmpPct = 6, earthPct = 5 }
		},
		[14] = {
			power = "Facho Boreal",
			desc = "[Passivo] +1 ML, +16 Velocidade | [Alvo >=4 SQMs] +6% Dano",
			stats = { ml = 1, speed = 16, sniperPct = 6 }
		},
		[15] = {
			power = "Lume do Caçador",
			desc = "[Passivo] +14 Velocidade, +6% Res. Terra | [Alvo >=4 SQMs] +6% Dano",
			stats = { speed = 14, sniperPct = 6, earthResPct = 6 }
		}
	},
	[26343] = { -- Burnt Out Devourer Core
		[12] = {
			power = "Núcleo Devorador",
			desc = "[Passivo] +5% Dano Death, 2% do dano Death/Energia em Mana (50% PvP) | [Ao abater monstro] +120 Mana (Recarga: 1.5s)",
			stats = { siphonManaPct = 2, deathPct = 5, killHealMana = 120 }
		},
		[14] = {
			power = "Núcleo Exaurido",
			desc = "[Passivo] +14 Mana/s, +3% Mana Leech, +5% Dano Gelo",
			stats = { manaRegen = 14, manaLeech = 3, icePct = 5 }
		}
	}
}

-- Variantes ativas / aliases para itens com tempo de uso ou brilho
SuperPromotions.AFFINITY_ALIASES = {
	[2640] = 6132, -- Soft Boots ativa
	[2206] = 2169, -- Time Ring ativo
	[18528] = 18408, -- Prismatic Ring ativo
	[26183] = 26199, -- Collar of Green Plasma ativo
	[26198] = 26182, -- Collar of Blue Plasma inativo
	[26200] = 26184, -- Collar of Red Plasma inativo
	[26186] = 26185, -- Ring of Blue Plasma ativo
	[26188] = 26187, -- Ring of Green Plasma ativo
	[26190] = 26189, -- Ring of Red Plasma ativo
	[25424] = 25423, -- Ferumbras' Amulet variante
	[25421] = 25422, -- Ferumbras' Staff variante weapons.xml
	[29032] = 29212, -- Starlight Vial base
	[29033] = 29212, -- Starlight Vial carregado
	[6301] = 6300, -- Death Ring ativo
	[29034] = 29213, -- Sun Catcher base
	[29035] = 29213, -- Sun Catcher carregado
	[9933] = 9932, -- Firewalker Boots inativa
	[2202] = 2165, -- Stealth Ring ativo
	[2203] = 2166, -- Power Ring ativo
	[2204] = 2167, -- Energy Ring ativo
	[2205] = 2168, -- Life Ring ativo
	[2210] = 2207, -- Sword Ring ativo
	[2211] = 2208, -- Axe Ring ativo
	[2212] = 2209, -- Club Ring ativo
	[2215] = 2213, -- Dwarven Ring ativo
	[2216] = 2214, -- Ring of Healing ativo
	[2343] = 2342, -- Helmet of the Ancients encantado
	[7745] = 7383, -- Fiery Relic Sword
	[7764] = 7383, -- Icy Relic Sword
	[7855] = 7383, -- Earth Relic Sword
	[7870] = 7383, -- Energy Relic Sword
	[7746] = 7384, -- Fiery Mystic Blade
	[7765] = 7384, -- Icy Mystic Blade
	[7856] = 7384, -- Earth Mystic Blade
	[7871] = 7384, -- Energy Mystic Blade
	[7756] = 7415, -- Fiery Cranial Basher
	[7775] = 7415, -- Icy Cranial Basher
	[7866] = 7415, -- Earth Cranial Basher
	[7881] = 7415, -- Energy Cranial Basher
	[8906] = 8905, -- Fiery Rainbow Shield
	[8907] = 8905, -- Icy Rainbow Shield
	[8908] = 8905, -- Sparking Rainbow Shield
	[8909] = 8905, -- Terran Rainbow Shield
	[10309] = 10310, -- Claw of The Noxious Spawn variante
	[10311] = 10310, -- Claw of The Noxious Spawn ativa
	[10312] = 10310, -- Claw of The Noxious Spawn exaurida
	[10314] = 10310, -- Claw of The Noxious Spawn variante 2
	[10315] = 10310, -- Claw of The Noxious Spawn variante 3
	[13580] = 12498, -- Fish Tail ativo
	[22646] = 22645, -- Snow Globe ativo
	[24790] = 24717, -- Enchanted Werewolf Amulet ativo
	[24788] = 24744, -- Enchanted Werewolf Helmet ativo
	[26131] = 26130, -- Tiara of Power ativa
	[26132] = 26133, -- Void Boots ativa
	[2163] = 2162, -- Magic Light Wand acesa
	[18389] = 18388, -- Crystal Lamp acesa
	[18392] = 18391, -- Glowing Mushroom aceso
	[29030] = 29211, -- Moon Mirror base
	[29031] = 29211 -- Moon Mirror carregado
}

for aliasId, baseId in pairs(SuperPromotions.AFFINITY_ALIASES) do
	if SuperPromotions.AFFINITY_ITEMS[baseId] then
		SuperPromotions.AFFINITY_ITEMS[aliasId] = SuperPromotions.AFFINITY_ITEMS[baseId]
	end
end

function SuperPromotions.resolveAffinityId(itemId)
	return SuperPromotions.AFFINITY_ALIASES[itemId] or itemId
end

local function getCombatState(pid)
	local st = SuperPromotions.combatState[pid]
	if not st then
		st = {
			cds = {},
			stacks = {},
			classRes = {},
			totemExpiresMs = 0,
			barrier = { amount = 0, untilMs = 0, durationMs = 4500 },
			potionFuryUntilMs = 0,
			potionFuryPct = 0,
			capBonusActive = false,
			capDodgeBonus = 0,
			lastActiveCombatMs = 0,
			lastSoulTickAt = 0
		}
		SuperPromotions.combatState[pid] = st
	end
	if not st.classRes then
		st.classRes = {}
	end
	return st
end

local function clearAffinityConditions(player)
	player:removeCondition(CONDITION_ATTRIBUTES, SuperPromotions.AFFINITY_COND_ATTR)
	player:removeCondition(CONDITION_HASTE, SuperPromotions.AFFINITY_COND_HASTE)
	player:removeCondition(CONDITION_REGENERATION, SuperPromotions.AFFINITY_COND_REGEN)
	if player.setBagWeightReductionPct then
		player:setBagWeightReductionPct(0)
	end
	if player.setArmorPenPct then
		player:setArmorPenPct(0)
	end
end

local function clearTemporaryAffinityConditions(player)
	player:removeCondition(CONDITION_HASTE, SuperPromotions.AFFINITY_COND_TEMP_HASTE)
	player:removeCondition(CONDITION_ATTRIBUTES, SuperPromotions.AFFINITY_COND_TEMP_ATTR)
end

local function isOutsidePz(player)
	if not player or player:isRemoved() then
		return false
	end
	return player:getZone() ~= ZONE_PROTECTION
end

local function isPvpCombat(attacker, target)
	return attacker and target and attacker:isPlayer() and target:isPlayer()
end

local function isMonsterTarget(target)
	return target and target:isMonster() and not target:getMaster() and not target:isRemoved() and target:getHealth() > 0
end

local function safeCombatHealth(casterId, target, combatType, minDmg, maxDmg, effect, distEffect)
	if not target or target:isRemoved() or target:getHealth() <= 0 then
		return false
	end
	local prevProc = SuperPromotions.procGuard
	local prevReflect = SuperPromotions.reflectGuard
	SuperPromotions.procGuard = true
	SuperPromotions.reflectGuard = true
	local ok = pcall(doTargetCombatHealth, casterId, target, combatType, minDmg, maxDmg, effect)
	SuperPromotions.procGuard = prevProc
	SuperPromotions.reflectGuard = prevReflect
	if ok and distEffect then
		local caster = Player(casterId)
		if caster and not caster:isRemoved() then
			local cPos = caster:getPosition()
			local tPos = target:getPosition()
			if cPos.z == tPos.z then
				cPos:sendDistanceEffect(tPos, distEffect)
			end
		end
	end
	return ok
end

local function applyTempHaste(player, speedBonus, durationMs)
	if not player or player:isRemoved() or not speedBonus or speedBonus <= 0 then
		return
	end
	local haste = Condition(CONDITION_HASTE, SuperPromotions.AFFINITY_COND_TEMP_HASTE)
	haste:setParameter(CONDITION_PARAM_TICKS, durationMs or 3000)
	haste:setParameter(CONDITION_PARAM_SPEED, speedBonus * 2)
	player:addCondition(haste, true)
end

local function applyTempAttr(player, params, durationMs)
	if not player or player:isRemoved() or type(params) ~= "table" then
		return
	end
	local cond = Condition(CONDITION_ATTRIBUTES, SuperPromotions.AFFINITY_COND_TEMP_ATTR)
	cond:setParameter(CONDITION_PARAM_TICKS, durationMs or 4000)
	for k, v in pairs(params) do
		cond:setParameter(k, v)
	end
	player:addCondition(cond, true)
end

local function grantBarrier(player, amount, durationMs)
	if not player or player:isRemoved() or amount <= 0 then
		return 0
	end
	local caps = SuperPromotions.CAPS
	local maxAllowed = math.min(caps.barrierHardCap, math.max(100, math.floor(player:getMaxHealth() * (caps.barrierMaxPct / 100))))
	local pid = player:getId()
	local st = getCombatState(pid)
	local nowMs = os.mtime()
	local current = (st.barrier.untilMs >= nowMs) and st.barrier.amount or 0
	local nextAmt = math.min(maxAllowed, current + math.floor(amount))
	if nextAmt <= current and st.barrier.untilMs >= nowMs then
		return 0
	end
	local durMs = durationMs or 4500
	st.barrier.amount = nextAmt
	st.barrier.untilMs = nowMs + durMs
	st.barrier.durationMs = durMs
	sendAffinityHudBuff(player, {
		k = "barrier",
		name = "Barreira de Absorção",
		info = nextAmt .. " HP",
		dur = durMs,
		val = nextAmt,
		cat = "def"
	})
	return nextAmt
end

function SuperPromotions.grantBarrier(player, amount, durationMs)
	return grantBarrier(player, amount, durationMs)
end

function SuperPromotions.sendClassBuffHud(player, evt)
	return sendAffinityHudBuff(player, evt)
end

function SuperPromotions.getClassResource(player, key)
	if not player or not key then
		return 0
	end
	local st = getCombatState(player:getId())
	local entry = st.classRes and st.classRes[key]
	if not entry or entry.expiresMs < os.mtime() then
		return 0
	end
	return entry.count or 0
end

function SuperPromotions.addClassResource(player, key, delta, maxVal, durationMs, hudName, cat)
	if not player or not key then
		return 0
	end
	local st = getCombatState(player:getId())
	local nowMs = os.mtime()
	local entry = st.classRes[key]
	local cur = (entry and entry.expiresMs >= nowMs) and (entry.count or 0) or 0
	local nextVal = math.max(0, math.min(maxVal or 5, cur + (delta or 1)))
	local dur = durationMs or 14000
	st.classRes[key] = { count = nextVal, expiresMs = nowMs + dur, durationMs = dur, name = hudName, maxVal = maxVal or 5, cat = cat or "charge" }
	if hudName then
		sendAffinityHudBuff(player, {
			k = "cls:" .. key,
			name = hudName,
			info = string.format("%d/%d", nextVal, maxVal or 5),
			dur = dur,
			stacks = nextVal,
			maxStacks = maxVal or 5,
			cat = cat or "charge"
		})
	end
	return nextVal
end

function SuperPromotions.consumeClassResource(player, key)
	if not player or not key then
		return 0
	end
	local st = getCombatState(player:getId())
	local nowMs = os.mtime()
	local entry = st.classRes[key]
	local cur = (entry and entry.expiresMs >= nowMs) and (entry.count or 0) or 0
	st.classRes[key] = nil
	sendAffinityHudBuff(player, { k = "cls:" .. key, name = (entry and entry.name) or key, dur = 0, rem = 0, cat = (entry and entry.cat) or "charge" })
	return cur
end

function SuperPromotions.consumeHpSacrifice(player, pctCurrentHp, minRemainPctMaxHp)
	if not player or player:isRemoved() then
		return 0
	end
	local curHp = player:getHealth()
	local maxHp = math.max(1, player:getMaxHealth())
	local floorHp = math.floor(maxHp * ((minRemainPctMaxHp or 25) / 100))
	if curHp <= floorHp then
		return 0
	end
	local cost = math.floor(curHp * ((pctCurrentHp or 5) / 100))
	cost = math.min(cost, curHp - floorHp)
	if cost > 0 then
		player:addHealth(-cost)
	end
	return cost
end

function SuperPromotions.addSeraphSeal(player, target, durationSec)
	if not player or not target or target == player or target:isRemoved() then
		return 0
	end
	local tid = target:getId()
	local now = os.time()
	local cur = SuperPromotions.activeMarks[tid]
	local stacks = (cur and cur.kind == "seraph" and cur.untilTs >= now) and (cur.stacks or 1) or 0
	stacks = math.min(3, stacks + 1)
	SuperPromotions.activeMarks[tid] = { kind = "seraph", pct = 4 * stacks, stacks = stacks, untilTs = now + (durationSec or 6), ownerId = player:getId() }
	target:getPosition():sendMagicEffect(CONST_ME_HOLYDAMAGE)
	sendAffinityHudBuff(player, { k = "cls:seraph", name = "Selo Serafico", info = string.format("%d/3 Selos", stacks), dur = (durationSec or 6) * 1000, stacks = stacks, maxStacks = 3, cat = "off" })
	return stacks
end

function SuperPromotions.consumeSeraphSeals(target)
	if not target then
		return 0
	end
	local tid = target:getId()
	local cur = SuperPromotions.activeMarks[tid]
	if cur and cur.kind == "seraph" and cur.untilTs >= os.time() then
		local stacks = cur.stacks or 1
		SuperPromotions.activeMarks[tid] = nil
		return stacks
	end
	return 0
end

function SuperPromotions.pulseTemplarAura(player, radius, barrierPct, healBase)
	if not player or player:isRemoved() then
		return 0
	end
	local pos = player:getPosition()
	local r = radius or 3
	local specs = Game.getSpectators(pos, false, true, r, r, r, r)
	if not specs then
		return 0
	end
	local count = 0
	local party = player:getParty()
	for i = 1, #specs do
		local ally = specs[i]
		if ally and ally:isPlayer() and (ally == player or (party and ally:getParty() == party)) then
			if ally ~= player then
				local bAmt = math.max(80, math.floor(ally:getMaxHealth() * ((barrierPct or 4) / 100)))
				if SuperPromotions.isSuperPromoted(ally) then
					grantBarrier(ally, bAmt, 4000)
				end
				if healBase and healBase > 0 then
					ally:addHealth(healBase)
				end
				ally:getPosition():sendMagicEffect(CONST_ME_IRON_AEGIS)
				count = count + 1
			end
		end
	end
	return count
end

function SuperPromotions.pullMonstersToCenter(player, centerPos, radius, maxPull)
	if not player or not centerPos then
		return 0
	end
	local centerTile = Tile(centerPos)
	if not centerTile or centerTile:hasFlag(TILESTATE_PROTECTIONZONE) then
		return 0
	end
	local r = radius or 2
	local specs = Game.getSpectators(centerPos, false, false, r, r, r, r)
	if not specs then
		return 0
	end
	local pulled = 0
	for i = 1, #specs do
		if pulled >= (maxPull or 6) then
			break
		end
		local mob = specs[i]
		if mob and mob:isMonster() and not mob:getMaster() and not mob:isRemoved() then
			local mPos = mob:getPosition()
			local mType = mob:getType()
			local isBoss = mType and (mType:isBoss() or mob:getMaxHealth() >= 25000)
			if not isBoss and mPos.z == centerPos.z then
				local dist = mPos:getDistance(centerPos)
				if dist >= 2 and dist <= r then
					local dx = (centerPos.x > mPos.x) and 1 or ((centerPos.x < mPos.x) and -1 or 0)
					local dy = (centerPos.y > mPos.y) and 1 or ((centerPos.y < mPos.y) and -1 or 0)
					local stepPos = Position(mPos.x + dx, mPos.y + dy, mPos.z)
					local stepTile = Tile(stepPos)
					if stepTile and not stepTile:hasFlag(TILESTATE_PROTECTIONZONE) and not stepTile:hasFlag(TILESTATE_BLOCKSOLID) and not stepTile:getTopCreature() and player:isSightClear(stepPos, true) then
						mob:teleportTo(stepPos, true)
						stepPos:sendMagicEffect(CONST_ME_PURPLESMOKE)
						pulled = pulled + 1
					end
				end
			end
		end
	end
	return pulled
end

local function getScaleStatValue(player, scaleStat)
	if not player then
		return 0
	end
	if scaleStat == "ml" then
		return player:getMagicLevel()
	elseif scaleStat == "distance" then
		return player:getEffectiveSkillLevel(SKILL_DISTANCE)
	elseif scaleStat == "shielding" then
		return player:getEffectiveSkillLevel(SKILL_SHIELD)
	elseif scaleStat == "melee" then
		return math.max(
			player:getEffectiveSkillLevel(SKILL_SWORD),
			player:getEffectiveSkillLevel(SKILL_AXE),
			player:getEffectiveSkillLevel(SKILL_CLUB)
		)
	elseif scaleStat == "maxhp" then
		return math.floor(player:getMaxHealth() / 40)
	end
	return player:getLevel()
end

local function addStatNumeric(acc, s, key, maxCap)
	if s[key] and s[key] ~= 0 then
		local val = acc[key] + s[key]
		if maxCap then
			val = math.min(maxCap, val)
		end
		acc[key] = val
	end
end

local function accumulateEquipStats(acc, s)
	if not s then
		return
	end
	local caps = SuperPromotions.CAPS
	addStatNumeric(acc, s, "ml", caps.mlMax)
	if s.melee then
		acc.sword = math.min(caps.skillMax, acc.sword + s.melee)
		acc.axe = math.min(caps.skillMax, acc.axe + s.melee)
		acc.club = math.min(caps.skillMax, acc.club + s.melee)
	end
	addStatNumeric(acc, s, "sword", caps.skillMax)
	addStatNumeric(acc, s, "axe", caps.skillMax)
	addStatNumeric(acc, s, "club", caps.skillMax)
	addStatNumeric(acc, s, "distance", caps.skillMax)
	addStatNumeric(acc, s, "shielding", caps.skillMax)
	addStatNumeric(acc, s, "maxHp", caps.maxHpMax)
	addStatNumeric(acc, s, "maxMana", caps.maxManaMax)
	addStatNumeric(acc, s, "hpRegen", caps.hpRegenMax)
	addStatNumeric(acc, s, "manaRegen", caps.manaRegenMax)
	addStatNumeric(acc, s, "soulRegen", caps.soulRegenMax)

	addStatNumeric(acc, s, "critChance", caps.critChanceMax)
	addStatNumeric(acc, s, "critDamage", caps.critDamageMax)
	addStatNumeric(acc, s, "lifeLeech", caps.lifeLeechMax)
	addStatNumeric(acc, s, "manaLeech", caps.manaLeechMax)
	addStatNumeric(acc, s, "speed", caps.speedMax)
	addStatNumeric(acc, s, "firePct", caps.elementalMax)
	addStatNumeric(acc, s, "energyPct", caps.elementalMax)
	addStatNumeric(acc, s, "deathPct", caps.elementalMax)
	addStatNumeric(acc, s, "earthPct", caps.elementalMax)
	addStatNumeric(acc, s, "icePct", caps.elementalMax)
	addStatNumeric(acc, s, "holyPct", caps.elementalMax)
	addStatNumeric(acc, s, "physicalPct", caps.elementalMax)
	addStatNumeric(acc, s, "healAmpPct", caps.healAmpMax)
	addStatNumeric(acc, s, "holyProcPct", caps.holyProcMax)
	addStatNumeric(acc, s, "siphonManaPct", caps.siphonManaMax)
	addStatNumeric(acc, s, "executePct", caps.executeMax)
	addStatNumeric(acc, s, "reductionPct", caps.reductionEquipMax)
	addStatNumeric(acc, s, "lowHpDefPct", caps.lowHpDefMax)
	addStatNumeric(acc, s, "boxDefPct", caps.boxDefMax)
	addStatNumeric(acc, s, "manaShieldEffPct", caps.manaShieldEffMax)
	addStatNumeric(acc, s, "reflectPct", caps.reflectMax)
	addStatNumeric(acc, s, "dodgePct", caps.dodgeMax)
	addStatNumeric(acc, s, "armorPenPct", caps.armorPenMax)
	addStatNumeric(acc, s, "bagWeightReductionPct", caps.bagWeightMax)
	addStatNumeric(acc, s, "potionAmpPct", caps.potionAmpMax)

	addStatNumeric(acc, s, "dotAmpPct", caps.dotAmpMax)
	addStatNumeric(acc, s, "ccAmpPct", caps.ccAmpMax)
	addStatNumeric(acc, s, "highManaDmgPct", caps.highManaDmgMax)
	addStatNumeric(acc, s, "lowHpOffPct", caps.lowHpOffMax)
	addStatNumeric(acc, s, "sniperPct", caps.sniperMax)
	addStatNumeric(acc, s, "closeRangePct", caps.closeRangeMax)
	addStatNumeric(acc, s, "berserkTakenPct", caps.berserkTakenMax)

	addStatNumeric(acc, s, "fireResPct", caps.elemResMax)
	addStatNumeric(acc, s, "iceResPct", caps.elemResMax)
	addStatNumeric(acc, s, "energyResPct", caps.elemResMax)
	addStatNumeric(acc, s, "earthResPct", caps.elemResMax)
	addStatNumeric(acc, s, "deathResPct", caps.elemResMax)
	addStatNumeric(acc, s, "holyResPct", caps.elemResMax)
	addStatNumeric(acc, s, "physResPct", caps.elemResMax)

	if s.capSpeedThreshold and s.capSpeedThreshold > 0 then
		if acc.capSpeedThreshold == 0 or s.capSpeedThreshold < acc.capSpeedThreshold then
			acc.capSpeedThreshold = s.capSpeedThreshold
		end
		acc.capSpeedBonus = math.min(20, acc.capSpeedBonus + (s.capSpeedBonus or 0))
		acc.capDodgeBonus = math.min(4, acc.capDodgeBonus + (s.capDodgeBonus or 0))
	end
	if s.killHealHp then acc.killHealHp = math.min(500, acc.killHealHp + s.killHealHp) end
	if s.killHealMana then acc.killHealMana = math.min(350, acc.killHealMana + s.killHealMana) end
	if s.killHasteSpeed then acc.killHasteSpeed = math.min(35, acc.killHasteSpeed + s.killHasteSpeed) end
	if s.killSoulChance then acc.killSoulChance = math.min(50, acc.killSoulChance + s.killSoulChance) end

	if s.potionExtraMana then acc.potionExtraMana = math.min(350, acc.potionExtraMana + s.potionExtraMana) end
	if s.potionExtraHp then acc.potionExtraHp = math.min(550, acc.potionExtraHp + s.potionExtraHp) end
	if s.potionSpeed then acc.potionSpeed = math.min(30, acc.potionSpeed + s.potionSpeed) end
	if s.potionCleanse then acc.potionCleanse = true end
	if s.potionBarrierPct then acc.potionBarrierPct = math.min(10, acc.potionBarrierPct + s.potionBarrierPct) end
	if s.potionFuryPct then acc.potionFuryPct = math.min(10, acc.potionFuryPct + s.potionFuryPct) end

	if s.bleedChance then
		acc.bleedChance = math.min(35, acc.bleedChance + s.bleedChance)
		acc.bleedDmg = math.max(acc.bleedDmg, s.bleedDmg or 60)
	end
	if s.burnChance then
		acc.burnChance = math.min(35, acc.burnChance + s.burnChance)
		acc.burnDmg = math.max(acc.burnDmg, s.burnDmg or 55)
	end
	if s.poisonChance then
		acc.poisonChance = math.min(35, acc.poisonChance + s.poisonChance)
		acc.poisonDmg = math.max(acc.poisonDmg, s.poisonDmg or 55)
	end
	if s.curseChance then
		acc.curseChance = math.min(35, acc.curseChance + s.curseChance)
		acc.curseDmg = math.max(acc.curseDmg, s.curseDmg or 60)
	end
	if s.frostSlowChance then
		acc.frostSlowChance = math.min(35, acc.frostSlowChance + s.frostSlowChance)
		acc.frostSlowPct = math.max(acc.frostSlowPct, s.frostSlowPct or 28)
	end
	if s.chainShockChance then
		acc.chainShockChance = math.min(30, acc.chainShockChance + s.chainShockChance)
		acc.chainShockDmg = math.max(acc.chainShockDmg, s.chainShockDmg or 60)
	end
end

local function applyClassPassives(acc, pStats)
	if not pStats then
		return
	end
	local caps = SuperPromotions.CAPS
	if pStats.firePct then acc.firePct = acc.firePct + pStats.firePct end
	if pStats.energyPct then acc.energyPct = acc.energyPct + pStats.energyPct end
	if pStats.deathPct then acc.deathPct = acc.deathPct + pStats.deathPct end
	if pStats.earthPct then acc.earthPct = acc.earthPct + pStats.earthPct end
	if pStats.icePct then acc.icePct = acc.icePct + pStats.icePct end
	if pStats.holyPct then acc.holyPct = acc.holyPct + pStats.holyPct end
	if pStats.healAmpPct then acc.healAmpPct = acc.healAmpPct + pStats.healAmpPct end
	if pStats.holyProcPct then acc.holyProcPct = acc.holyProcPct + pStats.holyProcPct end
	if pStats.siphonManaPct then acc.siphonManaPct = acc.siphonManaPct + pStats.siphonManaPct end
	if pStats.executePct then acc.executePct = acc.executePct + pStats.executePct end
	if pStats.dotAmpPct then acc.dotAmpPct = math.min(caps.dotAmpMax, acc.dotAmpPct + pStats.dotAmpPct) end
	if pStats.ccAmpPct then acc.ccAmpPct = math.min(caps.ccAmpMax, acc.ccAmpPct + pStats.ccAmpPct) end
	if pStats.manaShieldEffPct then acc.manaShieldEffPct = math.min(caps.manaShieldEffMax, acc.manaShieldEffPct + pStats.manaShieldEffPct) end
	if pStats.lifeLeech then acc.lifeLeech = math.min(caps.lifeLeechMax, acc.lifeLeech + pStats.lifeLeech) end
	if pStats.speed then acc.speed = math.min(caps.speedMax, acc.speed + pStats.speed) end
	if pStats.reductionPct then
		acc.reductionPct = math.min(caps.reductionEquipMax, acc.reductionPct + pStats.reductionPct)
	end
	if pStats.reflectPct then
		acc.reflectPct = math.min(caps.reflectMax, acc.reflectPct + pStats.reflectPct)
	end
end

local function applyDynamicHaste(player, acc, st, emitCapEvent)
	local totalSpeed = acc.speed
	local capActive = false
	local capDodge = 0
	if acc.capSpeedThreshold > 0 then
		local freeOz = math.floor((player:getFreeCapacity() or 0) / 100)
		if freeOz >= acc.capSpeedThreshold then
			capActive = true
			totalSpeed = math.min(SuperPromotions.CAPS.speedMax, totalSpeed + acc.capSpeedBonus)
			capDodge = acc.capDodgeBonus
		end
	end
	local prevCapActive = st.capBonusActive
	st.capBonusActive = capActive
	st.capDodgeBonus = capDodge
	if emitCapEvent and prevCapActive ~= capActive and SuperPromotions.isSuperPromoted(player) then
		sendHudOpcode(player, {
			t = "c",
			capActive = capActive,
			capSpeedBonus = capActive and acc.capSpeedBonus or 0,
			capDodgeBonus = capActive and acc.capDodgeBonus or 0
		})
	end

	player:removeCondition(CONDITION_HASTE, SuperPromotions.AFFINITY_COND_HASTE)
	if totalSpeed > 0 then
		local haste = Condition(CONDITION_HASTE, SuperPromotions.AFFINITY_COND_HASTE)
		haste:setParameter(CONDITION_PARAM_TICKS, -1)
		haste:setParameter(CONDITION_PARAM_SPEED, totalSpeed * 2)
		player:addCondition(haste, true)
	end
end

local HUD_STAT_KEYS = {
	"ml", "sword", "axe", "club", "distance", "shielding",
	"maxHp", "maxMana", "critChance", "critDamage",
	"lifeLeech", "manaLeech", "speed", "hpRegen", "manaRegen", "soulRegen",
	"firePct", "energyPct", "deathPct", "earthPct", "icePct", "holyPct", "physicalPct",
	"healAmpPct", "holyProcPct", "reductionPct", "executePct",
	"reflectPct", "siphonManaPct",
	"armorPenPct", "bagWeightReductionPct", "potionAmpPct",
	"dodgePct", "lowHpDefPct", "boxDefPct", "manaShieldEffPct",
	"dotAmpPct", "ccAmpPct", "highManaDmgPct", "lowHpOffPct",
	"sniperPct", "closeRangePct", "berserkTakenPct",
	"fireResPct", "iceResPct", "energyResPct", "earthResPct", "deathResPct", "holyResPct", "physResPct",
	"capSpeedThreshold", "capSpeedBonus", "capDodgeBonus",
	"killHealHp", "killHealMana", "killHasteSpeed", "killSoulChance",
	"potionExtraMana", "potionExtraHp", "potionSpeed", "potionBarrierPct", "potionFuryPct",
	"bleedChance", "burnChance", "poisonChance", "curseChance", "frostSlowChance", "chainShockChance"
}

local function getMechMeta(stats, m)
	if stats and stats.mechMeta and m then
		return stats.mechMeta[m]
	end
	return nil
end

function SuperPromotions.sendAffinityHudSnapshot(player)
	if not player or not SuperPromotions.isSuperPromoted(player) then
		return false
	end
	if not player:isUsingOtClient() then
		return false
	end
	local pid = player:getId()
	local vocId = player:getVocation():getId()
	local classInfo = SuperPromotions.CLASSES[vocId]
	local stats = SuperPromotions.playerStats[pid]
	if not classInfo or not stats then
		return false
	end
	local st = getCombatState(pid)
	local nowMs = os.mtime()

	local outStats = {}
	for i = 1, #HUD_STAT_KEYS do
		local k = HUD_STAT_KEYS[i]
		local v = stats[k]
		if type(v) == "number" and v ~= 0 then
			outStats[k] = v
		end
	end
	if stats.potionCleanse then
		outStats.potionCleanse = true
	end
	if st.capBonusActive then
		outStats.capBonusActive = true
	end

	local activeBuffs = {}
	if st.barrier and st.barrier.amount > 0 and st.barrier.untilMs > nowMs then
		activeBuffs[#activeBuffs + 1] = {
			k = "barrier",
			name = "Barreira de Absorção",
			info = st.barrier.amount .. " HP",
			dur = st.barrier.durationMs or 4500,
			rem = st.barrier.untilMs - nowMs,
			val = st.barrier.amount,
			cat = "def"
		}
	end
	if (st.potionFuryUntilMs or 0) > nowMs and (st.potionFuryPct or 0) > 0 then
		activeBuffs[#activeBuffs + 1] = {
			k = "potion_fury",
			name = "Fúria da Poção",
			info = "+" .. st.potionFuryPct .. "% Dano",
			dur = 4000,
			rem = st.potionFuryUntilMs - nowMs,
			cat = "off"
		}
	end
	for i = 1, #(stats.mechanics or {}) do
		local m = stats.mechanics[i]
		local meta = getMechMeta(stats, m)
		if m.kind == "charge" and m.id then
			local entry = st.stacks[m.id]
			if entry and entry.count > 0 and entry.expiresMs > nowMs then
				activeBuffs[#activeBuffs + 1] = {
					k = "charge:" .. m.id,
					name = (meta and meta.power) or "Acúmulo Arcano",
					info = string.format("Cargas %d/%d", entry.count, m.maxStacks or 4),
					dur = m.durationMs or 6500,
					rem = entry.expiresMs - nowMs,
					stacks = entry.count,
					maxStacks = m.maxStacks or 4,
					cat = "charge"
				}
			end
		elseif m.kind == "last_stand" then
			local cdUntil = SuperPromotions.lastStandCds[player:getGuid()] or 0
			if cdUntil > nowMs then
				activeBuffs[#activeBuffs + 1] = {
					k = "last_stand",
					name = (meta and meta.power) or "Último Recurso",
					info = string.format("-%d%% Dano (Recarga)", m.hitMitigatePct or 35),
					dur = m.icdMs or 50000,
					rem = cdUntil - nowMs,
					cat = "def"
				}
			end
		end
	end

	if st.classRes then
		for rKey, entry in pairs(st.classRes) do
			if entry and (entry.count or 0) > 0 and (entry.expiresMs or 0) > nowMs then
				activeBuffs[#activeBuffs + 1] = {
					k = "cls:" .. rKey,
					name = entry.name or rKey,
					info = string.format("%d/%d", entry.count, entry.maxVal or 5),
					dur = entry.durationMs or 14000,
					rem = entry.expiresMs - nowMs,
					stacks = entry.count,
					maxStacks = entry.maxVal or 5,
					cat = entry.cat or "charge"
				}
			end
		end
	end

	return sendHudOpcode(player, {
		t = "s",
		super = true,
		vocId = vocId,
		vocName = classInfo.name,
		items = stats.hudItems or {},
		stats = outStats,
		buffs = activeBuffs
	})
end

function SuperPromotions.onHudExtendedOpcode(player, opcode, buffer)
	if not player or not player:isPlayer() or opcode ~= SuperPromotions.config.affinityHudOpcode then
		return true
	end
	if not SuperPromotions.isSuperPromoted(player) then
		return true
	end
	local req = parseOpcodeBuffer(buffer)
	if req.action == "hello" or req.action == "sync" then
		SuperPromotions.syncAffinity(player, true)
	end
	return true
end

function SuperPromotions.syncAffinity(player, forceHudSync)
	if not player or not player:isPlayer() then
		return
	end
	local pid = player:getId()
	local vocId = player:getVocation():getId()

	if not SuperPromotions.CLASSES[vocId] then
		if SuperPromotions.activeSignatures[pid] then
			clearAffinityConditions(player)
			clearTemporaryAffinityConditions(player)
			SuperPromotions.activeSignatures[pid] = nil
			SuperPromotions.playerStats[pid] = nil
			SuperPromotions.sendAffinityHudReset(player)
		end
		return
	end

	local sigParts = { tostring(vocId) }
	for slot = CONST_SLOT_HEAD, CONST_SLOT_AMMO do
		local item = player:getSlotItem(slot)
		sigParts[#sigParts + 1] = item and tostring(item:getId()) or "0"
	end
	local sig = table.concat(sigParts, ":")
	if SuperPromotions.activeSignatures[pid] == sig then
		if forceHudSync then
			SuperPromotions.sendAffinityHudSnapshot(player)
		end
		return
	end
	SuperPromotions.activeSignatures[pid] = sig

	local acc = {
		ml = 0, sword = 0, axe = 0, club = 0, distance = 0, shielding = 0,
		maxHp = 0, maxMana = 0, critChance = 0, critDamage = 0,
		lifeLeech = 0, manaLeech = 0, speed = 0, hpRegen = 0, manaRegen = 0, soulRegen = 0,
		firePct = 0, energyPct = 0, deathPct = 0, earthPct = 0, icePct = 0, holyPct = 0, physicalPct = 0,
		healAmpPct = 0, holyProcPct = 0, reductionPct = 0, executePct = 0,
		reflectPct = 0, siphonManaPct = 0,
		armorPenPct = 0, bagWeightReductionPct = 0, potionAmpPct = 0,
		dodgePct = 0, lowHpDefPct = 0, boxDefPct = 0, manaShieldEffPct = 0,
		dotAmpPct = 0, ccAmpPct = 0, highManaDmgPct = 0, lowHpOffPct = 0,
		sniperPct = 0, closeRangePct = 0, berserkTakenPct = 0,
		fireResPct = 0, iceResPct = 0, energyResPct = 0, earthResPct = 0, deathResPct = 0, holyResPct = 0, physResPct = 0,
		capSpeedThreshold = 0, capSpeedBonus = 0, capDodgeBonus = 0,
		killHealHp = 0, killHealMana = 0, killHasteSpeed = 0, killSoulChance = 0,
		potionExtraMana = 0, potionExtraHp = 0, potionSpeed = 0, potionCleanse = false, potionBarrierPct = 0, potionFuryPct = 0,
		bleedChance = 0, bleedDmg = 0,
		burnChance = 0, burnDmg = 0,
		poisonChance = 0, poisonDmg = 0,
		curseChance = 0, curseDmg = 0,
		frostSlowChance = 0, frostSlowPct = 0,
		chainShockChance = 0, chainShockDmg = 0,
		mechanics = {},
		hasChargeId = {},
		hudItems = {},
		mechMeta = {}
	}

	-- Soma afinidades ocultas nos 10 slots (deduplicado por ID canonico)
	local seenCanonical = {}
	for slot = CONST_SLOT_HEAD, CONST_SLOT_AMMO do
		local item = player:getSlotItem(slot)
		if item then
			local iid = item:getId()
			local canonicalId = SuperPromotions.resolveAffinityId(iid)
			local entry = SuperPromotions.AFFINITY_ITEMS[canonicalId]
			local aff = entry and entry[vocId]
			if aff and not seenCanonical[canonicalId] then
				seenCanonical[canonicalId] = true
				local itType = ItemType(iid)
				local cid = (itType and itType:getId() > 0 and itType:getClientId() > 0) and itType:getClientId() or iid
				local itemName = item:getName()
				acc.hudItems[#acc.hudItems + 1] = {
					id = iid,
					cid = cid,
					name = itemName,
					power = aff.power or ""
				}
				accumulateEquipStats(acc, aff.stats)
				local mechList = aff.mechanics
				if mechList then
					for i = 1, #mechList do
						local m = mechList[i]
						acc.mechanics[#acc.mechanics + 1] = m
						acc.mechMeta[m] = { power = aff.power or "", itemName = itemName }
						if m.kind == "charge" and m.id then
							acc.hasChargeId[m.id] = true
						end
					end
				end
			end
		end
	end

	-- Passivas inatas da super classe somam respeitando os tetos combinados
	applyClassPassives(acc, SuperPromotions.CLASS_PASSIVES[vocId])

	SuperPromotions.playerStats[pid] = acc
	local st = getCombatState(pid)
	for chargeId in pairs(st.stacks) do
		if not acc.hasChargeId[chargeId] then
			st.stacks[chargeId] = nil
		end
	end

	clearAffinityConditions(player)

	if player.setBagWeightReductionPct and acc.bagWeightReductionPct > 0 then
		player:setBagWeightReductionPct(acc.bagWeightReductionPct)
	end
	if player.setArmorPenPct and acc.armorPenPct > 0 then
		player:setArmorPenPct(acc.armorPenPct)
	end

	local hasAttr = acc.ml > 0 or acc.sword > 0 or acc.axe > 0 or acc.club > 0
		or acc.distance > 0 or acc.shielding > 0 or acc.maxHp > 0 or acc.maxMana > 0
		or acc.critChance > 0 or acc.critDamage > 0 or acc.lifeLeech > 0 or acc.manaLeech > 0

	if hasAttr then
		local cond = Condition(CONDITION_ATTRIBUTES, SuperPromotions.AFFINITY_COND_ATTR)
		cond:setParameter(CONDITION_PARAM_TICKS, -1)
		if acc.ml > 0 then cond:setParameter(CONDITION_PARAM_STAT_MAGICPOINTS, acc.ml) end
		if acc.sword > 0 then cond:setParameter(CONDITION_PARAM_SKILL_SWORD, acc.sword) end
		if acc.axe > 0 then cond:setParameter(CONDITION_PARAM_SKILL_AXE, acc.axe) end
		if acc.club > 0 then cond:setParameter(CONDITION_PARAM_SKILL_CLUB, acc.club) end
		if acc.distance > 0 then cond:setParameter(CONDITION_PARAM_SKILL_DISTANCE, acc.distance) end
		if acc.shielding > 0 then cond:setParameter(CONDITION_PARAM_SKILL_SHIELD, acc.shielding) end
		if acc.maxHp > 0 then cond:setParameter(CONDITION_PARAM_STAT_MAXHITPOINTS, acc.maxHp) end
		if acc.maxMana > 0 then cond:setParameter(CONDITION_PARAM_STAT_MAXMANAPOINTS, acc.maxMana) end
		if acc.critChance > 0 then cond:setParameter(CONDITION_PARAM_SKILL_CRITICAL_HIT_CHANCE, acc.critChance) end
		if acc.critDamage > 0 then cond:setParameter(CONDITION_PARAM_SKILL_CRITICAL_HIT_DAMAGE, acc.critDamage) end
		if acc.lifeLeech > 0 then
			cond:setParameter(CONDITION_PARAM_SKILL_LIFE_LEECH_CHANCE, 100)
			cond:setParameter(CONDITION_PARAM_SKILL_LIFE_LEECH_AMOUNT, acc.lifeLeech)
		end
		if acc.manaLeech > 0 then
			cond:setParameter(CONDITION_PARAM_SKILL_MANA_LEECH_CHANCE, 100)
			cond:setParameter(CONDITION_PARAM_SKILL_MANA_LEECH_AMOUNT, acc.manaLeech)
		end
		player:addCondition(cond, true)
	end

	applyDynamicHaste(player, acc, st)

	if acc.hpRegen > 0 or acc.manaRegen > 0 then
		local regen = Condition(CONDITION_REGENERATION, SuperPromotions.AFFINITY_COND_REGEN)
		regen:setParameter(CONDITION_PARAM_TICKS, -1)
		if acc.hpRegen > 0 then
			regen:setParameter(CONDITION_PARAM_HEALTHGAIN, acc.hpRegen)
			regen:setParameter(CONDITION_PARAM_HEALTHTICKS, 1000)
		end
		if acc.manaRegen > 0 then
			regen:setParameter(CONDITION_PARAM_MANAGAIN, acc.manaRegen)
			regen:setParameter(CONDITION_PARAM_MANATICKS, 1000)
		end
		player:addCondition(regen, true)
	end
	SuperPromotions.sendAffinityHudSnapshot(player)
end

local function ensureSynced(player, nowMs)
	if not player or not SuperPromotions.isSuperPromoted(player) then
		return nil
	end
	local pid = player:getId()
	local st = getCombatState(pid)
	local stats = SuperPromotions.playerStats[pid]
	if not stats or (nowMs - st.lastSigCheckMs) >= 250 then
		st.lastSigCheckMs = nowMs
		SuperPromotions.syncAffinity(player)
		stats = SuperPromotions.playerStats[pid]
	end
	return stats, st
end

local function delayedSync(playerId)
	local player = Player(playerId)
	if player then
		SuperPromotions.syncAffinity(player)
	end
end

function SuperPromotions.scheduleSync(playerId)
	addEvent(delayedSync, 50, playerId)
end

function SuperPromotions.syncAllOnline()
	for _, p in ipairs(Game.getPlayers()) do
		if p and SuperPromotions.CLASSES[p:getVocation():getId()] then
			SuperPromotions.syncAffinity(p)
		end
	end
end

function SuperPromotions.onAffinityTick()
	local now = os.time()
	for tid, mark in pairs(SuperPromotions.activeMarks) do
		if not mark or mark.untilTs < now then
			SuperPromotions.activeMarks[tid] = nil
		end
	end

	for _, p in ipairs(Game.getPlayers()) do
		if p and SuperPromotions.isSuperPromoted(p) then
			local pid = p:getId()
			local stats = SuperPromotions.playerStats[pid]
			local st = getCombatState(pid)
			if stats then
				if stats.capSpeedThreshold > 0 then
					local freeOz = math.floor((p:getFreeCapacity() or 0) / 100)
					local shouldActive = (freeOz >= stats.capSpeedThreshold)
					if shouldActive ~= st.capBonusActive then
						applyDynamicHaste(p, stats, st, true)
					end
				end
				if stats.soulRegen > 0 and isOutsidePz(p) and p:getSoul() < p:getMaxSoul() then
					if (now - st.lastSoulTickAt) >= 12 then
						st.lastSoulTickAt = now
						p:addSoul(math.min(stats.soulRegen, p:getMaxSoul() - p:getSoul()))
					end
				end
			end
		end
	end
end

function SuperPromotions.onDeath(player)
	if not player then
		return
	end
	local st = SuperPromotions.config.storages
	if player:getStorageValue(st.inArena) == 1 or isPositionInArenaRegion(player:getPosition()) then
		player:setStorageValue(st.inArena, -1)
		player:setStorageValue(st.arenaSlot, -1)
		if not SuperPromotions.isArenaStaff(player) and player:getStorageValue(st.sentinelKilled) ~= 1 then
			player:setStorageValue(st.trialFailed, 1)
		end
		clearSavedReturnPos(player)
		releaseArenasOwnedBy(player:getGuid())
	end
	local pid = player:getId()
	local cState = SuperPromotions.combatState[pid]
	if cState then
		cState.barrier.amount = 0
		cState.barrier.untilMs = 0
		cState.stacks = {}
		cState.classRes = {}
		cState.totemExpiresMs = 0
		cState.potionFuryUntilMs = 0
	end
	clearTemporaryAffinityConditions(player)
	SuperPromotions.sendAffinityHudClear(player)
end

function SuperPromotions.onLogout(player)
	if player then
		SuperPromotions.clientHasUi[player:getId()] = nil
	end
	if not player then
		return
	end
	local st = SuperPromotions.config.storages
	local inside = player:getStorageValue(st.inArena) == 1 or isPositionInArenaRegion(player:getPosition())
	if inside then
		releaseArenasOwnedBy(player:getGuid())
		player:setStorageValue(st.inArena, -1)
		player:setStorageValue(st.arenaSlot, -1)
		if not SuperPromotions.isArenaStaff(player) then
			if player:getStorageValue(st.sentinelKilled) ~= 1 then
				player:setStorageValue(st.trialFailed, 1)
				player:teleportTo(getSafeTemplePos(player))
			else
				player:teleportTo(getSavedReturnPos(player))
			end
		end
		clearSavedReturnPos(player)
	end
	local pid = player:getId()
	SuperPromotions.activeSignatures[pid] = nil
	SuperPromotions.playerStats[pid] = nil
	SuperPromotions.combatState[pid] = nil
	SuperPromotions.procCooldowns[pid] = nil
	SuperPromotions.dodgeCooldowns[pid] = nil
	local accId = player.getAccountId and player:getAccountId() or 0
	if accId and accId > 0 then
		local otherOnline = false
		for _, online in ipairs(Game.getPlayers()) do
			if online:getId() ~= pid and online:getAccountId() == accId then
				otherOnline = true
				break
			end
		end
		if not otherOnline then
			SuperPromotions.discoveryCache[accId] = nil
			SuperPromotions.discoveryCacheState[accId] = nil
		end
	end
end

local function triggerAllyPulse(player, radius, healBase, scaleStat, scaleMult, manaAmount, soloFactor, effect)
	if not player or player:isRemoved() or not isOutsidePz(player) then
		return false
	end
	local statVal = getScaleStatValue(player, scaleStat or "ml")
	local healAmt = math.floor((healBase or 100) + statVal * (scaleMult or 1.4))
	local amp = SuperPromotions.getHealingBonusPct(player, true)
	if amp > 0 then
		healAmt = math.floor(healAmt * (1 + amp / 100))
	end

	local bestTarget = nil
	local lowestRatio = 0.96
	local party = player:getParty()
	if party then
		local pPos = player:getPosition()
		local members = party:getMembers() or {}
		local leader = party:getLeader()
		local candidates = { player }
		if leader and leader ~= player then
			candidates[#candidates + 1] = leader
		end
		for i = 1, #members do
			if members[i] ~= player then
				candidates[#candidates + 1] = members[i]
			end
		end
		for i = 1, #candidates do
			local member = candidates[i]
			if member and member:isPlayer() and not member:isRemoved() and member:getHealth() > 0 then
				local mPos = member:getPosition()
				if mPos.z == pPos.z and pPos:getDistance(mPos) <= (radius or 4) then
					local ratio = member:getHealth() / math.max(1, member:getMaxHealth())
					if ratio < lowestRatio then
						lowestRatio = ratio
						bestTarget = member
					end
				end
			end
		end
	end

	if bestTarget then
		safeCombatHealth(0, bestTarget, COMBAT_HEALING, healAmt, healAmt, effect or CONST_ME_MAGIC_GREEN)
		if manaAmount and manaAmount > 0 then
			bestTarget:addMana(manaAmount)
		end
		return true
	end

	local factor = soloFactor or 0.5
	if factor > 0 and (player:getHealth() < player:getMaxHealth() or (manaAmount and manaAmount > 0)) then
		local selfHeal = math.floor(healAmt * factor)
		if selfHeal > 0 and player:getHealth() < player:getMaxHealth() then
			safeCombatHealth(0, player, COMBAT_HEALING, selfHeal, selfHeal, effect or CONST_ME_MAGIC_GREEN)
		end
		if manaAmount and manaAmount > 0 then
			player:addMana(math.floor(manaAmount * factor))
		end
		return true
	end
	return false
end

local function triggerMonsterSplash(attackerId, primaryTargetId, centerPos, radius, maxTargets, dmg, dmgType, effect, distEffect)
	local attacker = Player(attackerId)
	if not attacker or attacker:isRemoved() or dmg <= 0 then
		return
	end
	local r = radius or 2
	local specs = Game.getSpectators(centerPos, false, false, r, r, r, r)
	local hitCount = 0
	for _, spec in ipairs(specs) do
		if spec and spec:getId() ~= primaryTargetId and isMonsterTarget(spec) then
			safeCombatHealth(attackerId, spec, dmgType or COMBAT_ENERGYDAMAGE, -dmg, -dmg, effect or CONST_ME_ENERGYHIT, distEffect)
			hitCount = hitCount + 1
			if hitCount >= (maxTargets or 2) then
				break
			end
		end
	end
end

local function triggerEchoStrike(attackerId, targetId, dmg, dmgType, effect, distEffect)
	local attacker = Player(attackerId)
	local target = Creature(targetId)
	if not attacker or attacker:isRemoved() or not target or target:isRemoved() or target:getHealth() <= 0 then
		return
	end
	if not isOutsidePz(attacker) then
		return
	end
	local aPos = attacker:getPosition()
	local tPos = target:getPosition()
	if aPos.z ~= tPos.z or aPos:getDistance(tPos) > 8 then
		return
	end
	safeCombatHealth(attackerId, target, dmgType, -dmg, -dmg, effect, distEffect)
end

local function handleChargeMechanic(player, st, m, nowMs, target, isPvP)
	if not m.id then
		return
	end
	local climaxKey = "climax:" .. m.id
	if (st.cds[climaxKey] or 0) > nowMs then
		return
	end
	local stackKey = "stack:" .. m.id
	if (st.cds[stackKey] or 0) > nowMs then
		return
	end

	local entry = st.stacks[m.id]
	if not entry or entry.expiresMs < nowMs then
		entry = { count = 0, expiresMs = 0 }
		st.stacks[m.id] = entry
	end
	entry.count = entry.count + 1
	entry.expiresMs = nowMs + (m.durationMs or 6500)
	st.cds[stackKey] = nowMs + (m.stackIcdMs or 800)

	local pidStats = SuperPromotions.playerStats[player:getId()]
	local meta = getMechMeta(pidStats, m)
	local maxSt = m.maxStacks or 4
	if entry.count < maxSt then
		sendAffinityHudBuff(player, {
			k = "charge:" .. m.id,
			name = (meta and meta.power) or "Acúmulo Arcano",
			info = string.format("Cargas %d/%d", entry.count, maxSt),
			dur = m.durationMs or 6500,
			stacks = entry.count,
			maxStacks = maxSt,
			cat = "charge"
		})
		return
	end

	entry.count = 0
	entry.expiresMs = 0
	st.cds[climaxKey] = nowMs + (m.climaxIcdMs or 4500)
	sendAffinityHudBuff(player, {
		k = "charge:" .. m.id,
		name = (meta and meta.power) or "Acúmulo Arcano",
		dur = 0,
		rem = 0,
		cat = "charge"
	})
	sendAffinityHudBuff(player, {
		k = "climax:" .. m.id,
		name = (meta and meta.power) or "Clímax Arcano",
		info = "Clímax Ativado!",
		dur = m.climaxIcdMs or 4500,
		cat = "proc"
	})

	local pid = player:getId()
	local statVal = getScaleStatValue(player, m.scaleStat or "ml")
	local power = math.floor((m.baseDmg or 120) + statVal * (m.scaleMult or 1.6))
	if isPvP then
		power = math.max(1, math.floor(power * 0.5))
	end

	if m.climaxType == "burst" and target and not target:isRemoved() then
		addEvent(triggerEchoStrike, 1, pid, target:getId(), power, m.dmgType or COMBAT_FIREDAMAGE, m.effect or CONST_ME_EXPLOSIONHIT, m.distEffect)
	elseif m.climaxType == "area_burst" and target and not target:isRemoved() then
		local tPos = target:getPosition()
		addEvent(triggerEchoStrike, 1, pid, target:getId(), power, m.dmgType or COMBAT_FIREDAMAGE, m.effect or CONST_ME_FIREAREA)
		if not isPvP then
			addEvent(triggerMonsterSplash, 1, pid, target:getId(), tPos, 1, 3, math.max(1, math.floor(power * 0.75)), m.dmgType or COMBAT_FIREDAMAGE, m.effect or CONST_ME_FIREAREA)
		end
	elseif m.climaxType == "heal_pulse" then
		triggerAllyPulse(player, 4, m.baseDmg or 140, m.scaleStat or "ml", m.scaleMult or 1.6, m.manaAmt or 0, 0.7, m.effect or CONST_ME_MAGIC_GREEN)
	elseif m.climaxType == "barrier" then
		local bAmt = math.floor(player:getMaxHealth() * ((m.barrierPct or 9) / 100))
		if grantBarrier(player, bAmt, 4500) > 0 then
			player:getPosition():sendMagicEffect(m.effect or CONST_ME_MAGIC_BLUE)
		end
	elseif m.climaxType == "area_slow" and target and not target:isRemoved() then
		local tPos = target:getPosition()
		local eff = m.effect or CONST_ME_ICETORNADO
		addEvent(triggerEchoStrike, 1, pid, target:getId(), power, m.dmgType or COMBAT_ICEDAMAGE, eff)
		applyAffinitySlow(target, m.slowPct or 28, 2600, eff)
		if not isPvP then
			addEvent(triggerMonsterSplash, 1, pid, target:getId(), tPos, 1, 3, math.max(1, math.floor(power * 0.75)), m.dmgType or COMBAT_ICEDAMAGE, eff)
		end
	elseif m.climaxType == "mana_surge" then
		local mGain = math.max(40, math.floor(player:getMaxMana() * ((m.manaPct or 5) / 100)))
		player:addMana(mGain)
		player:getPosition():sendMagicEffect(m.effect or CONST_ME_MAGIC_BLUE)
	elseif m.climaxType == "vital_surge" then
		local hGain = math.max(50, math.floor(player:getMaxHealth() * ((m.healPct or 4) / 100)))
		local mGain = math.max(30, math.floor(player:getMaxMana() * ((m.manaPct or 3) / 100)))
		player:addHealth(hGain)
		player:addMana(mGain)
		player:getPosition():sendMagicEffect(m.effect or CONST_ME_MAGIC_GREEN)
	end
end

local function processHealMechanics(player, nowMs)
	if not isOutsidePz(player) or SuperPromotions.procGuard then
		return
	end
	local stats, st = ensureSynced(player, nowMs)
	if not stats or not stats.mechanics then
		return
	end
	local firedPulse, firedBarrier = false, false
	for i = 1, #stats.mechanics do
		local m = stats.mechanics[i]
		if m.kind == "ally_pulse" and m.trigger == "heal" and not firedPulse then
			local cdKey = "ally_pulse:" .. (m.id or tostring(i))
			if (st.cds[cdKey] or 0) <= nowMs then
				if triggerAllyPulse(player, m.radius or 4, m.healBase or 120, m.scaleStat or "ml", m.scaleMult or 1.6, m.manaAmount or 0, m.soloFactor or 0.5, m.effect) then
					local icd = m.icdMs or 4000
					st.cds[cdKey] = nowMs + icd
					firedPulse = true
					local meta = getMechMeta(stats, m)
					sendAffinityHudBuff(player, {
						k = cdKey,
						name = (meta and meta.power) or "Pulso Vital",
						info = "Cura em Grupo",
						dur = icd,
						cat = "heal"
					})
				end
			end
		elseif m.kind == "barrier" and m.trigger == "on_heal" and not firedBarrier then
			local cdKey = "barrier:" .. (m.id or "heal")
			if (st.cds[cdKey] or 0) <= nowMs then
				local bAmt = math.floor(player:getMaxHealth() * ((m.pctMaxHp or 7) / 100))
				if grantBarrier(player, bAmt, m.durationMs or 4500) > 0 then
					st.cds[cdKey] = nowMs + (m.icdMs or 8000)
					player:getPosition():sendMagicEffect(m.effect or CONST_ME_MAGIC_BLUE)
					firedBarrier = true
				end
			end
		elseif m.kind == "charge" and m.trigger == "heal" then
			handleChargeMechanic(player, st, m, nowMs, nil, false)
		end
	end
end

function SuperPromotions.getHealingBonusPct(player, skipProc)
	if not player then
		return 0
	end
	local nowMs = os.mtime()
	local stats = ensureSynced(player, nowMs)
	local total = stats and (stats.healAmpPct or 0) or 0
	local stStorage = SuperPromotions.config.storages
	if player:getStorageValue(stStorage.terraSanctuaryUntil) >= os.time() then
		total = total + 15
	end
	if not skipProc and SuperPromotions.isSuperPromoted(player) then
		processHealMechanics(player, nowMs)
	end
	return total
end

function SuperPromotions.getPlayerPotionAmpPct(player)
	if not player or not SuperPromotions.isSuperPromoted(player) then
		return 0
	end
	local stats = ensureSynced(player, os.mtime())
	return stats and math.min(SuperPromotions.CAPS.potionAmpMax, stats.potionAmpPct or 0) or 0
end

local CLEANSE_CONDITIONS = {
	CONDITION_POISON,
	CONDITION_FIRE,
	CONDITION_ENERGY,
	CONDITION_BLEEDING,
	CONDITION_CURSED,
	CONDITION_PARALYZE
}

function SuperPromotions.onUsePotion(player, itemId, potion)
	if not player or not SuperPromotions.isSuperPromoted(player) then
		return
	end
	local nowMs = os.mtime()
	local stats, st = ensureSynced(player, nowMs)
	if not stats or not st then
		return
	end
	local hasSynergy = (stats.potionExtraMana > 0) or (stats.potionExtraHp > 0) or (stats.potionSpeed > 0)
		or stats.potionCleanse or (stats.potionBarrierPct > 0) or (stats.potionFuryPct > 0)
	if not hasSynergy then
		return
	end
	if (st.cds["potion_react"] or 0) > nowMs then
		return
	end

	st.cds["potion_react"] = nowMs + 8000
	if stats.potionExtraMana > 0 then
		player:addMana(stats.potionExtraMana)
	end
	if stats.potionExtraHp > 0 then
		player:addHealth(stats.potionExtraHp)
	end
	local emittedPotionTimed = false
	if stats.potionSpeed > 0 then
		applyTempHaste(player, stats.potionSpeed, 3500)
		emittedPotionTimed = true
		sendAffinityHudBuff(player, {
			k = "potion_haste",
			name = "Impulso da Poção",
			info = "+" .. stats.potionSpeed .. " Vel.",
			dur = 3500,
			cat = "util"
		})
	end
	if stats.potionCleanse then
		for i = 1, #CLEANSE_CONDITIONS do
			local cType = CLEANSE_CONDITIONS[i]
			if player:hasCondition(cType) then
				player:removeCondition(cType)
				break
			end
		end
	end
	if isOutsidePz(player) then
		if stats.potionBarrierPct > 0 then
			local bAmt = math.floor(player:getMaxHealth() * (stats.potionBarrierPct / 100))
			if grantBarrier(player, bAmt, 4500) > 0 then
				emittedPotionTimed = true
			end
		end
		if stats.potionFuryPct > 0 then
			st.potionFuryUntilMs = nowMs + 4000
			st.potionFuryPct = stats.potionFuryPct
			emittedPotionTimed = true
			sendAffinityHudBuff(player, {
				k = "potion_fury",
				name = "Fúria da Poção",
				info = "+" .. stats.potionFuryPct .. "% Dano",
				dur = 4000,
				cat = "off"
			})
		end
	end
	if not emittedPotionTimed then
		sendAffinityHudBuff(player, {
			k = "potion_react",
			name = "Sinergia de Poção",
			info = "Ativada",
			dur = 8000,
			cat = "util"
		})
	end
	player:getPosition():sendMagicEffect(CONST_ME_MAGIC_GREEN)
end

function SuperPromotions.handleAffinityKill(player, target)
	if not player or not target or not SuperPromotions.isSuperPromoted(player) then
		return
	end
	if not isMonsterTarget(target) then
		return
	end
	local tName = target:getName():lower()
	if SuperPromotions.TRIAL_BOSS_NAMES[tName] then
		return
	end
	local nowMs = os.mtime()
	local stats, st = ensureSynced(player, nowMs)
	if not stats or not st then
		return
	end

	if (stats.killHealHp > 0 or stats.killHealMana > 0 or stats.killHasteSpeed > 0) and (st.cds["on_kill"] or 0) <= nowMs then
		st.cds["on_kill"] = nowMs + 1500
		if stats.killHealHp > 0 then
			player:addHealth(stats.killHealHp)
		end
		if stats.killHealMana > 0 then
			player:addMana(stats.killHealMana)
		end
		if stats.killHasteSpeed > 0 then
			applyTempHaste(player, stats.killHasteSpeed, 3000)
			sendAffinityHudBuff(player, {
				k = "kill_haste",
				name = "Ímpeto ao Abater",
				info = "+" .. stats.killHasteSpeed .. " Vel.",
				dur = 3000,
				cat = "kill"
			})
		else
			local parts = {}
			if stats.killHealHp > 0 then parts[#parts + 1] = "+" .. stats.killHealHp .. " HP" end
			if stats.killHealMana > 0 then parts[#parts + 1] = "+" .. stats.killHealMana .. " MP" end
			sendAffinityHudBuff(player, {
				k = "kill_vital",
				name = "Sifão ao Abater",
				info = table.concat(parts, " "),
				dur = 1500,
				cat = "kill"
			})
		end
		player:getPosition():sendMagicEffect(CONST_ME_MAGIC_RED)
	end

	if stats.killSoulChance > 0 and player:getSoul() < player:getMaxSoul() and (st.cds["soul_kill"] or 0) <= nowMs then
		st.cds["soul_kill"] = nowMs + 12000
		if math.random(1, 100) <= stats.killSoulChance then
			player:addSoul(1)
			player:getPosition():sendMagicEffect(CONST_ME_MAGIC_BLUE)
			sendAffinityHudBuff(player, {
				k = "kill_soul",
				name = "Colheita de Alma",
				info = "+1 Soul",
				dur = 12000,
				cat = "util"
			})
		end
	end
end

function SuperPromotions.onCombatSpell(player, normalDamage, elementDamage, elementType, changeDamage)
	if not player or SuperPromotions.procGuard or not SuperPromotions.isSuperPromoted(player) then
		return normalDamage, elementDamage, elementType, changeDamage
	end
	local nowMs = os.mtime()
	local stats, st = ensureSynced(player, nowMs)
	if not stats or not st then
		return normalDamage, elementDamage, elementType, changeDamage
	end

	if normalDamage < 0 then
		st.lastActiveCombatMs = nowMs
		if isOutsidePz(player) and stats.mechanics then
			for i = 1, #stats.mechanics do
				local m = stats.mechanics[i]
				if m.kind == "mana_refund" and (m.trigger == "attack" or not m.trigger) then
					local cdKey = "mana_refund:" .. (m.id or tostring(i))
					if (st.cds[cdKey] or 0) <= nowMs then
						local manaPct = (player:getMana() / math.max(1, player:getMaxMana())) * 100
						if manaPct <= (m.maxManaBelowPct or 100) then
							local icd = m.icdMs or 2200
							st.cds[cdKey] = nowMs + icd
							local gain = m.refundMana or math.max(25, math.floor(player:getMaxMana() * ((m.refundPct or 1.5) / 100)))
							player:addMana(gain)
							if m.effect then
								player:getPosition():sendMagicEffect(m.effect)
							end
							local meta = getMechMeta(stats, m)
							sendAffinityHudBuff(player, {
								k = cdKey,
								name = (meta and meta.power) or "Refluxo de Mana",
								info = "+" .. gain .. " Mana",
								dur = icd,
								cat = "util"
							})
							break
						end
					end
				end
			end
		end
	elseif normalDamage > 0 then
		local healPct = SuperPromotions.getHealingBonusPct(player, true)
		if healPct > 0 then
			normalDamage = math.floor(normalDamage * (1 + healPct / 100))
		end
		processHealMechanics(player, nowMs)
		if isOutsidePz(player) and stats.mechanics then
			for i = 1, #stats.mechanics do
				local m = stats.mechanics[i]
				if m.kind == "mana_refund" and m.trigger == "heal" then
					local cdKey = "mana_refund:" .. (m.id or tostring(i))
					if (st.cds[cdKey] or 0) <= nowMs then
						local icd = m.icdMs or 2500
						local gain = m.refundMana or 40
						st.cds[cdKey] = nowMs + icd
						player:addMana(gain)
						local meta = getMechMeta(stats, m)
						sendAffinityHudBuff(player, {
							k = cdKey,
							name = (meta and meta.power) or "Refluxo de Mana",
							info = "+" .. gain .. " Mana",
							dur = icd,
							cat = "util"
						})
					end
				end
			end
		end
	end
	return normalDamage, elementDamage, elementType, changeDamage
end

local function applyAffinityDot(target, attackerId, condType, tickDmg, effect, isPvP)
	if not target or target:isRemoved() or tickDmg <= 0 then
		return
	end
	local finalTick = isPvP and math.max(1, math.floor(tickDmg * 0.5)) or math.max(1, math.floor(tickDmg))
	local cond = Condition(condType)
	cond:setParameter(CONDITION_PARAM_DELAYED, true)
	cond:setParameter(CONDITION_PARAM_OWNER, attackerId)
	cond:addDamage(3, 1000, -finalTick)
	target:addCondition(cond)
	if effect then
		target:getPosition():sendMagicEffect(effect)
	end
end

local function applyAffinitySlow(target, slowPct, durationMs, effect)
	if not target or target:isRemoved() or target:hasCondition(CONDITION_PARALYZE) then
		return
	end
	local factor = -math.min(0.45, math.max(0.15, (slowPct or 28) / 100))
	local slow = Condition(CONDITION_PARALYZE)
	slow:setParameter(CONDITION_PARAM_TICKS, durationMs or 2500)
	slow:setFormula(factor, 0, factor, 0)
	target:addCondition(slow)
	target:getPosition():sendMagicEffect(effect or CONST_ME_ICETORNADO)
end

local function hasRequiredCondition(target, req)
	if req == "fire" then return target:hasCondition(CONDITION_FIRE)
	elseif req == "bleed" then return target:hasCondition(CONDITION_BLEEDING)
	elseif req == "poison" then return target:hasCondition(CONDITION_POISON)
	elseif req == "curse" then return target:hasCondition(CONDITION_CURSED)
	elseif req == "slow" then return target:hasCondition(CONDITION_PARALYZE)
	end
	return false
end

local function hasAnyDotCondition(target)
	return target:hasCondition(CONDITION_FIRE)
		or target:hasCondition(CONDITION_BLEEDING)
		or target:hasCondition(CONDITION_POISON)
		or target:hasCondition(CONDITION_CURSED)
end

local ELEM_RESIST_MAP = {
	[COMBAT_FIREDAMAGE] = "fireResPct",
	[COMBAT_ICEDAMAGE] = "iceResPct",
	[COMBAT_ENERGYDAMAGE] = "energyResPct",
	[COMBAT_EARTHDAMAGE] = "earthResPct",
	[COMBAT_DEATHDAMAGE] = "deathResPct",
	[COMBAT_HOLYDAMAGE] = "holyResPct",
	[COMBAT_PHYSICALDAMAGE] = "physResPct"
}

function SuperPromotions.onDrainHealth(target, attacker, typePrimary, damagePrimary, typeSecondary, damageSecondary, colorPrimary, colorSecondary)
	if not target or not attacker or typePrimary == COMBAT_HEALING then
		return typePrimary, damagePrimary, typeSecondary, damageSecondary, colorPrimary, colorSecondary
	end

	local now = os.time()
	local nowMs = os.mtime()
	local stStorage = SuperPromotions.config.storages
	local isPvP = isPvpCombat(attacker, target)

	-- 1) MODIFICADORES OFENSIVOS (Super Promovido atacando; procGuard impede loops)
	if attacker:isPlayer() and SuperPromotions.isSuperPromoted(attacker) and not SuperPromotions.procGuard then
		local aid = attacker:getId()
		local stats, attState = ensureSynced(attacker, nowMs)
		local isDirectHit = attState and ((nowMs - (attState.lastActiveCombatMs or 0)) <= 35)

		if stats and attState then
			local mult = 1.0
			local vocId = attacker:getVocation():getId()
			local fireBonus = stats.firePct or 0
			if vocId == 11 and typePrimary == COMBAT_FIREDAMAGE and target ~= attacker and target:hasCondition(CONDITION_FIRE) then
				fireBonus = fireBonus + 6
			end
			local deathBonus = stats.deathPct or 0
			local energyBonus = stats.energyPct or 0
			local siphonPct = stats.siphonManaPct or 0
			if attacker:getStorageValue(stStorage.voidPactUntil) >= now then
				deathBonus = deathBonus + 10
				energyBonus = energyBonus + 10
				siphonPct = siphonPct + 4
			end
			local earthBonus = stats.earthPct or 0
			if attacker:getStorageValue(stStorage.terraSanctuaryUntil) >= now then
				earthBonus = earthBonus + 10
			end
			local execBonus = stats.executePct or 0
			local leechBonus = 0
			if attacker:getStorageValue(stStorage.bloodFrenzyUntil) >= now then
				execBonus = execBonus + 10
				leechBonus = 6
			end
			local holyProcBonus = stats.holyProcPct or 0
			if attacker:getStorageValue(stStorage.holyFocusUntil) >= now then
				holyProcBonus = holyProcBonus + 5
			end

			if typePrimary == COMBAT_FIREDAMAGE and fireBonus > 0 then
				mult = mult + (fireBonus / 100)
			elseif typePrimary == COMBAT_ENERGYDAMAGE and energyBonus > 0 then
				mult = mult + (energyBonus / 100)
			elseif typePrimary == COMBAT_DEATHDAMAGE and deathBonus > 0 then
				mult = mult + (deathBonus / 100)
			elseif typePrimary == COMBAT_EARTHDAMAGE and earthBonus > 0 then
				mult = mult + (earthBonus / 100)
			elseif typePrimary == COMBAT_ICEDAMAGE and (stats.icePct or 0) > 0 then
				mult = mult + (stats.icePct / 100)
			elseif typePrimary == COMBAT_HOLYDAMAGE and (stats.holyPct or 0) > 0 then
				mult = mult + (stats.holyPct / 100)
			elseif typePrimary == COMBAT_PHYSICALDAMAGE then
				local physBonus = stats.physicalPct or 0
				if attacker:getStorageValue(stStorage.bloodFrenzyUntil) >= now then
					physBonus = physBonus + 8
				end
				if physBonus > 0 then
					mult = mult + (physBonus / 100)
				end
			end

			if attacker:getStorageValue(stStorage.templarCitadelUntil) >= now then
				mult = math.max(0.70, mult - 0.15)
			end

			if execBonus > 0 and target ~= attacker and target:getHealth() <= math.floor(target:getMaxHealth() * 0.4) then
				mult = mult + (execBonus / 100)
			end

			local mark = SuperPromotions.activeMarks[target:getId()]
			if mark and mark.untilTs >= now then
				if mark.kind == "fire" and typePrimary == COMBAT_FIREDAMAGE then
					mult = mult + (mark.pct or 8) / 100
				elseif (mark.kind == "death" or mark.kind == "entropy") and (typePrimary == COMBAT_DEATHDAMAGE or typePrimary == COMBAT_ENERGYDAMAGE) then
					mult = mult + (mark.pct or 8) / 100
				elseif (mark.kind == "holy" or mark.kind == "seraph") and (typePrimary == COMBAT_HOLYDAMAGE or typePrimary == COMBAT_PHYSICALDAMAGE) then
					mult = mult + (mark.pct or 8) / 100
				elseif (mark.kind == "ice" or mark.kind == "crystal") and typePrimary == COMBAT_ICEDAMAGE then
					mult = mult + (mark.pct or 7) / 100
				elseif mark.kind == "earth" and typePrimary == COMBAT_EARTHDAMAGE then
					mult = mult + (mark.pct or 8) / 100
				elseif mark.kind == "phys" and typePrimary == COMBAT_PHYSICALDAMAGE then
					mult = mult + (mark.pct or 8) / 100
				end
			end

			if isDirectHit and target ~= attacker then
				local sitBonus = 0
				if stats.dotAmpPct > 0 and hasAnyDotCondition(target) then
					sitBonus = sitBonus + stats.dotAmpPct
				end
				if stats.ccAmpPct > 0 and target:hasCondition(CONDITION_PARALYZE) then
					sitBonus = sitBonus + stats.ccAmpPct
				end
				if stats.highManaDmgPct > 0 and attacker:getMana() >= math.floor(attacker:getMaxMana() * 0.70) then
					sitBonus = sitBonus + stats.highManaDmgPct
				end
				if stats.lowHpOffPct > 0 and attacker:getHealth() <= math.floor(attacker:getMaxHealth() * 0.50) then
					sitBonus = sitBonus + stats.lowHpOffPct
				end
				if attState.potionFuryUntilMs >= nowMs and attState.potionFuryPct > 0 then
					sitBonus = sitBonus + attState.potionFuryPct
				end
				if stats.sniperPct > 0 or stats.closeRangePct > 0 then
					local aPos = attacker:getPosition()
					local tPos = target:getPosition()
					if aPos.z == tPos.z then
						local dist = aPos:getDistance(tPos)
						if stats.sniperPct > 0 and dist >= 4 then
							sitBonus = sitBonus + stats.sniperPct
						end
						if stats.closeRangePct > 0 and dist <= 1 then
							sitBonus = sitBonus + stats.closeRangePct
						end
					end
				end
				if sitBonus > 0 then
					mult = mult + (math.min(35, sitBonus) / 100)
				end
			end

			if mult > 1.0 and damagePrimary > 0 then
				damagePrimary = math.floor(damagePrimary * mult)
			end

			if isDirectHit and holyProcBonus > 0 and target ~= attacker and typePrimary == COMBAT_PHYSICALDAMAGE and (typeSecondary == COMBAT_NONE or damageSecondary == 0) then
				local pct = isPvP and (holyProcBonus * 0.5) or holyProcBonus
				local bonusHoly = math.max(1, math.floor(damagePrimary * (pct / 100)))
				typeSecondary = COMBAT_HOLYDAMAGE
				damageSecondary = bonusHoly
			end
			if isDirectHit and vocId == 15 and target ~= attacker and typePrimary == COMBAT_PHYSICALDAMAGE and (attState.cds["cls_seraph_proc"] or 0) <= nowMs then
				if math.random(1, 100) <= 22 then
					attState.cds["cls_seraph_proc"] = nowMs + 1500
					SuperPromotions.addSeraphSeal(attacker, target, 6)
				end
			end

			if isDirectHit and siphonPct > 0 and target ~= attacker and (typePrimary == COMBAT_DEATHDAMAGE or typePrimary == COMBAT_ENERGYDAMAGE) and damagePrimary > 0 then
				local effSiphon = isPvP and (siphonPct * 0.5) or siphonPct
				local manaGain = math.max(1, math.floor(damagePrimary * (effSiphon / 100)))
				attacker:addMana(manaGain)
			end

			if isDirectHit and leechBonus > 0 and target ~= attacker and damagePrimary > 0 then
				local effLeech = isPvP and (leechBonus * 0.5) or leechBonus
				attacker:addHealth(math.max(1, math.floor(damagePrimary * (effLeech / 100))))
			end

			if isDirectHit and target ~= attacker and damagePrimary > 0 then
				if stats.bleedChance > 0 and typePrimary == COMBAT_PHYSICALDAMAGE and (attState.cds["dot_bleed"] or 0) <= nowMs then
					if math.random(1, 100) <= stats.bleedChance then
						attState.cds["dot_bleed"] = nowMs + 1600
						applyAffinityDot(target, aid, CONDITION_BLEEDING, stats.bleedDmg, CONST_ME_DRAWBLOOD, isPvP)
						sendAffinityHudBuff(attacker, { k = "dot_bleed", name = "Sangramento", info = stats.bleedDmg .. "/tick", dur = 1600, cat = "off" })
					end
				end
				if stats.burnChance > 0 and (typePrimary == COMBAT_FIREDAMAGE or typePrimary == COMBAT_PHYSICALDAMAGE) and (attState.cds["dot_burn"] or 0) <= nowMs then
					if math.random(1, 100) <= stats.burnChance then
						attState.cds["dot_burn"] = nowMs + 1600
						applyAffinityDot(target, aid, CONDITION_FIRE, stats.burnDmg, CONST_ME_HITBYFIRE, isPvP)
						sendAffinityHudBuff(attacker, { k = "dot_burn", name = "Queimadura", info = stats.burnDmg .. "/tick", dur = 1600, cat = "off" })
					end
				end
				if stats.poisonChance > 0 and (typePrimary == COMBAT_EARTHDAMAGE or typePrimary == COMBAT_PHYSICALDAMAGE) and (attState.cds["dot_poison"] or 0) <= nowMs then
					if math.random(1, 100) <= stats.poisonChance then
						attState.cds["dot_poison"] = nowMs + 1600
						applyAffinityDot(target, aid, CONDITION_POISON, stats.poisonDmg, CONST_ME_GREEN_RINGS, isPvP)
						sendAffinityHudBuff(attacker, { k = "dot_poison", name = "Veneno Oculto", info = stats.poisonDmg .. "/tick", dur = 1600, cat = "off" })
					end
				end
				if stats.curseChance > 0 and (typePrimary == COMBAT_DEATHDAMAGE or typePrimary == COMBAT_ENERGYDAMAGE or typePrimary == COMBAT_PHYSICALDAMAGE) and (attState.cds["dot_curse"] or 0) <= nowMs then
					if math.random(1, 100) <= stats.curseChance then
						attState.cds["dot_curse"] = nowMs + 1600
						applyAffinityDot(target, aid, CONDITION_CURSED, stats.curseDmg, CONST_ME_MORTAREA, isPvP)
						sendAffinityHudBuff(attacker, { k = "dot_curse", name = "Maldição", info = stats.curseDmg .. "/tick", dur = 1600, cat = "off" })
					end
				end
				if stats.frostSlowChance > 0 and (typePrimary == COMBAT_ICEDAMAGE or typePrimary == COMBAT_PHYSICALDAMAGE) and (attState.cds["frost_slow"] or 0) <= nowMs then
					if math.random(1, 100) <= stats.frostSlowChance then
						attState.cds["frost_slow"] = nowMs + 1800
						applyAffinitySlow(target, stats.frostSlowPct, 2600, CONST_ME_ICETORNADO)
						sendAffinityHudBuff(attacker, { k = "frost_slow", name = "Congelamento", info = "-" .. stats.frostSlowPct .. "% Vel. Alvo", dur = 2600, cat = "off" })
					end
				end
				if stats.chainShockChance > 0 and (typePrimary == COMBAT_ENERGYDAMAGE or typePrimary == COMBAT_PHYSICALDAMAGE) and (attState.cds["chain_shock"] or 0) <= nowMs then
					if math.random(1, 100) <= stats.chainShockChance then
						attState.cds["chain_shock"] = nowMs + 1600
						addEvent(triggerMonsterSplash, 1, aid, target:getId(), target:getPosition(), 2, 2, stats.chainShockDmg, COMBAT_ENERGYDAMAGE, CONST_ME_ENERGYHIT, CONST_ANI_ENERGY)
						sendAffinityHudBuff(attacker, { k = "chain_shock", name = "Descarga em Cadeia", info = stats.chainShockDmg .. " Dano", dur = 1600, cat = "off" })
					end
				end

				local mechs = stats.mechanics
				if mechs and #mechs > 0 then
					local firedExploit, firedEcho, firedRicochet, firedCleave, firedAtkBarrier, firedPulse = false, false, false, false, false, false
					for i = 1, #mechs do
						local m = mechs[i]
						if m.kind == "hybrid_split" and (typeSecondary == COMBAT_NONE or damageSecondary == 0) then
							if not m.fromType or typePrimary == m.fromType then
								local splitAmt = math.min(m.maxDmg or 260, math.max(1, math.floor(damagePrimary * (m.pct or 0.14))))
								if isPvP then splitAmt = math.max(1, math.floor(splitAmt * 0.5)) end
								typeSecondary = m.toType
								damageSecondary = splitAmt
							end
						elseif m.kind == "cond_exploit" and not firedExploit and hasRequiredCondition(target, m.requires) then
							local cdKey = "cond_exploit:" .. (m.id or m.requires)
							if (attState.cds[cdKey] or 0) <= nowMs then
								attState.cds[cdKey] = nowMs + (m.icdMs or 1800)
								local bonus = math.min(m.maxDmg or 420, math.floor(damagePrimary * (m.pctOfHit or 0.25) + (m.baseBonus or 50)))
								if isPvP then bonus = math.max(1, math.floor(bonus * 0.5)) end
								addEvent(triggerEchoStrike, 1, aid, target:getId(), bonus, m.dmgType or typePrimary, m.effect or CONST_ME_HITAREA)
								if (m.splashRadius or 0) > 0 and not isPvP then
									addEvent(triggerMonsterSplash, 1, aid, target:getId(), target:getPosition(), m.splashRadius, 3, math.floor(bonus * 0.65), m.dmgType or typePrimary, m.effect)
								end
								if m.healPct and m.healPct > 0 then
									attacker:addHealth(math.max(10, math.floor(bonus * m.healPct)))
								end
								if m.manaPct and m.manaPct > 0 then
									attacker:addMana(math.max(10, math.floor(bonus * m.manaPct)))
								end
								firedExploit = true
								local meta = getMechMeta(stats, m)
								sendAffinityHudBuff(attacker, { k = cdKey, name = (meta and meta.power) or "Explorar Condição", info = "+" .. bonus .. " Dano", dur = m.icdMs or 1800, cat = "off" })
							end
						elseif m.kind == "echo_strike" and not firedEcho then
							local cdKey = "echo:" .. (m.id or tostring(i))
							if (attState.cds[cdKey] or 0) <= nowMs then
								local typeOk = (not m.onlyType) or (typePrimary == m.onlyType)
								if typeOk and math.random(1, 100) <= (m.chance or 20) then
									local icd = m.icdMs or 2400
									attState.cds[cdKey] = nowMs + icd
									local echoDmg = math.min(m.maxDmg or 480, math.max(20, math.floor(damagePrimary * (m.pctOfHit or 0.40))))
									if isPvP then echoDmg = math.max(1, math.floor(echoDmg * 0.5)) end
									addEvent(triggerEchoStrike, m.delayMs or 160, aid, target:getId(), echoDmg, m.dmgType or typePrimary, m.effect or CONST_ME_HITAREA, m.distEffect)
									firedEcho = true
									local meta = getMechMeta(stats, m)
									sendAffinityHudBuff(attacker, { k = cdKey, name = (meta and meta.power) or "Golpe Eco", info = echoDmg .. " Dano", dur = icd, cat = "off" })
								end
							end
						elseif m.kind == "charge" and m.trigger == "hit" then
							if not m.onlyType or typePrimary == m.onlyType then
								handleChargeMechanic(attacker, attState, m, nowMs, target, isPvP)
							end
						elseif m.kind == "ricochet" and not firedRicochet then
							local cdKey = "ricochet:" .. (m.id or tostring(i))
							if (attState.cds[cdKey] or 0) <= nowMs and math.random(1, 100) <= (m.chance or 22) then
								local icd = m.icdMs or 1700
								attState.cds[cdKey] = nowMs + icd
								local rDmg = math.min(m.maxDmg or 360, math.max(25, math.floor(damagePrimary * (m.pctOfHit or 0.42))))
								addEvent(triggerMonsterSplash, 1, aid, target:getId(), target:getPosition(), m.radius or 2, m.maxTargets or 2, rDmg, m.dmgType or typePrimary, m.effect or CONST_ME_HITAREA, m.distEffect)
								firedRicochet = true
								local meta = getMechMeta(stats, m)
								sendAffinityHudBuff(attacker, { k = cdKey, name = (meta and meta.power) or "Ricochete", info = rDmg .. " Dano", dur = icd, cat = "off" })
							end
						elseif m.kind == "cleave_splash" and not firedCleave then
							local cdKey = "cleave:" .. (m.id or tostring(i))
							if (attState.cds[cdKey] or 0) <= nowMs and math.random(1, 100) <= (m.chance or 22) then
								local icd = m.icdMs or 1800
								attState.cds[cdKey] = nowMs + icd
								local cDmg = math.min(m.maxDmg or 400, math.max(30, math.floor(damagePrimary * (m.pctOfHit or 0.36))))
								addEvent(triggerMonsterSplash, 1, aid, target:getId(), target:getPosition(), m.radius or 1, m.maxTargets or 3, cDmg, m.dmgType or typePrimary, m.effect or CONST_ME_GROUNDSHAKER)
								firedCleave = true
								local meta = getMechMeta(stats, m)
								sendAffinityHudBuff(attacker, { k = cdKey, name = (meta and meta.power) or "Corte Amplo", info = cDmg .. " Dano", dur = icd, cat = "off" })
							end
						elseif m.kind == "barrier" and m.trigger == "on_attack" and not firedAtkBarrier then
							local cdKey = "barrier:" .. (m.id or "atk")
							if (attState.cds[cdKey] or 0) <= nowMs then
								local hpPct = (attacker:getHealth() / math.max(1, attacker:getMaxHealth())) * 100
								if hpPct <= (m.hpBelowPct or 100) then
									local bAmt = math.floor(attacker:getMaxHealth() * ((m.pctMaxHp or 7) / 100))
									if grantBarrier(attacker, bAmt, m.durationMs or 4500) > 0 then
										attState.cds[cdKey] = nowMs + (m.icdMs or 8000)
										attacker:getPosition():sendMagicEffect(m.effect or CONST_ME_MAGIC_BLUE)
										firedAtkBarrier = true
									end
								end
							end
						elseif m.kind == "ally_pulse" and m.trigger == "hit" and not firedPulse then
							local cdKey = "ally_pulse:" .. (m.id or tostring(i))
							if (attState.cds[cdKey] or 0) <= nowMs then
								if triggerAllyPulse(attacker, m.radius or 4, m.healBase or 100, m.scaleStat or "ml", m.scaleMult or 1.3, m.manaAmount or 0, m.soloFactor or 0.5, m.effect) then
									local icd = m.icdMs or 4500
									attState.cds[cdKey] = nowMs + icd
									firedPulse = true
									local meta = getMechMeta(stats, m)
									sendAffinityHudBuff(attacker, { k = cdKey, name = (meta and meta.power) or "Pulso Vital", info = "Cura Aliada", dur = icd, cat = "heal" })
								end
							end
						elseif m.kind == "elemental_mark" then
							local cdKey = "mark:" .. (m.id or m.markKind)
							if (attState.cds[cdKey] or 0) <= nowMs then
								local durSec = m.durationSec or 4
								attState.cds[cdKey] = nowMs + (m.icdMs or 3500)
								SuperPromotions.activeMarks[target:getId()] = {
									kind = m.markKind,
									pct = m.bonusPct or 8,
									untilTs = now + durSec
								}
								if m.effect then
									target:getPosition():sendMagicEffect(m.effect)
								end
								local meta = getMechMeta(stats, m)
								sendAffinityHudBuff(attacker, { k = cdKey, name = (meta and meta.power) or "Marca Elemental", info = string.format("+%d%% %s", m.bonusPct or 8, tostring(m.markKind or "")), dur = durSec * 1000, cat = "off" })
							end
						elseif m.kind == "vital_leech_proc" and m.trigger == "hit" then
							local cdKey = "vital:" .. (m.id or tostring(i))
							if (attState.cds[cdKey] or 0) <= nowMs and math.random(1, 100) <= (m.chance or 25) then
								local hpPct = (attacker:getHealth() / math.max(1, attacker:getMaxHealth())) * 100
								if hpPct <= (m.hpBelowPct or 100) then
									local icd = m.icdMs or 2000
									attState.cds[cdKey] = nowMs + icd
									local infoParts = {}
									if m.healPctMaxHp and m.healPctMaxHp > 0 then
										local hAmt = math.max(25, math.floor(attacker:getMaxHealth() * (m.healPctMaxHp / 100)))
										attacker:addHealth(hAmt)
										infoParts[#infoParts + 1] = "+" .. hAmt .. " HP"
									end
									if m.manaPctMaxMana and m.manaPctMaxMana > 0 then
										local mAmt = math.max(20, math.floor(attacker:getMaxMana() * (m.manaPctMaxMana / 100)))
										attacker:addMana(mAmt)
										infoParts[#infoParts + 1] = "+" .. mAmt .. " MP"
									end
									if m.effect then attacker:getPosition():sendMagicEffect(m.effect) end
									local meta = getMechMeta(stats, m)
									sendAffinityHudBuff(attacker, { k = cdKey, name = (meta and meta.power) or "Sifão Vital", info = table.concat(infoParts, " "), dur = icd, cat = "heal" })
								end
							end
						end
					end
				end
			end
		end
	end

	-- 2) MODIFICADORES DEFENSIVOS, BARREIRA, ESQUIVA, ULTIMO RECURSO E CONTRA-ATAQUE
	if target:isPlayer() and SuperPromotions.isSuperPromoted(target) then
		local tid = target:getId()
		local stats, defState = ensureSynced(target, nowMs)
		local caps = SuperPromotions.CAPS

		if stats and defState then
			local effDodge = math.min(caps.dodgeMax, (stats.dodgePct or 0) + (defState.capDodgeBonus or 0))
			if effDodge > 0 and attacker ~= target and not SuperPromotions.procGuard and damagePrimary > 0 then
				local lastDodge = SuperPromotions.dodgeCooldowns[tid] or 0
				if (nowMs - lastDodge) >= 1200 and math.random(1, 100) <= effDodge then
					SuperPromotions.dodgeCooldowns[tid] = nowMs
					target:getPosition():sendMagicEffect(CONST_ME_POFF)
					local emittedDodge = false
					if stats.mechanics then
						for i = 1, #stats.mechanics do
							local m = stats.mechanics[i]
							if m.kind == "dodge_react" then
								local cdKey = "dodge_react:" .. (m.id or tostring(i))
								if (defState.cds[cdKey] or 0) <= nowMs then
									local icd = m.icdMs or 2000
									defState.cds[cdKey] = nowMs + icd
									local meta = getMechMeta(stats, m)
									if m.hasteSpeed and m.hasteSpeed > 0 then
										local hMs = m.hasteMs or 2500
										applyTempHaste(target, m.hasteSpeed, hMs)
										emittedDodge = true
										sendAffinityHudBuff(target, { k = "dodge_haste", name = (meta and meta.power) or "Reflexo de Esquiva", info = "+" .. m.hasteSpeed .. " Vel.", dur = hMs, cat = "def" })
									end
									if m.manaGainPct and m.manaGainPct > 0 then
										target:addMana(math.max(20, math.floor(target:getMaxMana() * (m.manaGainPct / 100))))
									end
									if m.healGainPct and m.healGainPct > 0 then
										target:addHealth(math.max(30, math.floor(target:getMaxHealth() * (m.healGainPct / 100))))
									end
									if m.counterDmg and m.counterDmg > 0 then
										local tPos = target:getPosition()
										local aPos = attacker:getPosition()
										if tPos.z == aPos.z and tPos:getDistance(aPos) <= 6 then
											local cDmg = math.floor(m.counterDmg + getScaleStatValue(target, m.scaleStat or "distance") * (m.scaleMult or 0.9))
											if isPvP then cDmg = math.max(1, math.floor(cDmg * 0.5)) end
											addEvent(triggerEchoStrike, 1, tid, attacker:getId(), cDmg, m.dmgType or COMBAT_PHYSICALDAMAGE, m.effect or CONST_ME_HITAREA, m.distEffect)
										end
									end
									if not emittedDodge then
										emittedDodge = true
										sendAffinityHudBuff(target, { k = cdKey, name = (meta and meta.power) or "Contra-Esquiva", info = "Ativada", dur = icd, cat = "def" })
									end
								end
							elseif m.kind == "barrier" and m.trigger == "on_dodge" then
								local cdKey = "barrier:" .. (m.id or "dodge")
								if (defState.cds[cdKey] or 0) <= nowMs then
									local bAmt = math.floor(target:getMaxHealth() * ((m.pctMaxHp or 6) / 100))
									if grantBarrier(target, bAmt, m.durationMs or 4000) > 0 then
										defState.cds[cdKey] = nowMs + (m.icdMs or 7000)
									end
								end
							end
						end
					end
					if not emittedDodge then
						sendAffinityHudBuff(target, { k = "dodge", name = "Esquiva", info = "Dano Evitado", dur = 1200, cat = "def" })
					end
					return typePrimary, 0, typeSecondary, 0, colorPrimary, colorSecondary
				end
			end

			if defState.barrier.amount > 0 then
				if defState.barrier.untilMs < nowMs then
					defState.barrier.amount = 0
				elseif attacker ~= target and (damagePrimary + damageSecondary) > 0 then
					local absorbed = 0
					if damagePrimary > 0 then
						local take = math.min(defState.barrier.amount, damagePrimary)
						damagePrimary = damagePrimary - take
						defState.barrier.amount = defState.barrier.amount - take
						absorbed = absorbed + take
					end
					if damageSecondary > 0 and defState.barrier.amount > 0 then
						local take2 = math.min(defState.barrier.amount, damageSecondary)
						damageSecondary = damageSecondary - take2
						defState.barrier.amount = defState.barrier.amount - take2
						absorbed = absorbed + take2
					end
					if absorbed > 0 then
						target:getPosition():sendMagicEffect(CONST_ME_MAGIC_BLUE)
						if defState.barrier.amount <= 0 then
							sendAffinityHudBuff(target, { k = "barrier", name = "Barreira de Absorção", dur = 0, rem = 0, val = 0, cat = "def" })
						else
							sendAffinityHudUpdate(target, { k = "barrier", val = defState.barrier.amount, info = defState.barrier.amount .. " HP", rem = math.max(0, defState.barrier.untilMs - nowMs) })
						end
					end
					if damagePrimary == 0 and damageSecondary == 0 then
						return typePrimary, 0, typeSecondary, 0, colorPrimary, colorSecondary
					end
				end
			end

			local totalReduction = stats.reductionPct or 0
			if (stats.lowHpDefPct or 0) > 0 and target:getHealth() <= math.floor(target:getMaxHealth() * 0.45) then
				totalReduction = totalReduction + stats.lowHpDefPct
			end
			if (stats.boxDefPct or 0) > 0 and attacker ~= target then
				local tPos = target:getPosition()
				local aPos = attacker:getPosition()
				if tPos.z == aPos.z and tPos:getDistance(aPos) <= 1 then
					totalReduction = totalReduction + stats.boxDefPct
				end
			end
			if (stats.manaShieldEffPct or 0) > 0 and target:hasCondition(CONDITION_MANASHIELD) then
				totalReduction = totalReduction + stats.manaShieldEffPct
			end
			local resKey = ELEM_RESIST_MAP[typePrimary]
			if resKey and (stats[resKey] or 0) > 0 then
				totalReduction = totalReduction + stats[resKey]
			end

			if target:getStorageValue(stStorage.voidAegisUntil) >= now then totalReduction = totalReduction + 15 end
			if target:getStorageValue(stStorage.wardenWardUntil) >= now then totalReduction = totalReduction + 14 end
			if target:getStorageValue(stStorage.templarBastionUntil) >= now then totalReduction = totalReduction + 14 end
			if target:getStorageValue(stStorage.ironStanceUntil) >= now then totalReduction = totalReduction + 16 end
			if target:getStorageValue(stStorage.templarCitadelUntil) >= now then totalReduction = totalReduction + 16 end

			if attacker:isMonster() then
				local attMark = SuperPromotions.activeMarks[attacker:getId()]
				if attMark and attMark.kind == "entropy" and attMark.untilTs >= now then
					totalReduction = totalReduction + 10
				end
			end

			if totalReduction > 0 then
				totalReduction = math.min(caps.reductionTotalMax, totalReduction)
				local factor = 1 - (totalReduction / 100)
				if damagePrimary > 0 then damagePrimary = math.max(1, math.floor(damagePrimary * factor)) end
				if damageSecondary > 0 then damageSecondary = math.max(1, math.floor(damageSecondary * factor)) end
			end

			local dmgAmpTaken = stats.berserkTakenPct or 0
			if target:getStorageValue(stStorage.infernoOverdriveUntil) >= now and typePrimary == COMBAT_PHYSICALDAMAGE then
				dmgAmpTaken = dmgAmpTaken + 8
			end
			if target:getStorageValue(stStorage.voidPactUntil) >= now then dmgAmpTaken = dmgAmpTaken + 10 end
			if target:getStorageValue(stStorage.bloodFrenzyUntil) >= now then dmgAmpTaken = dmgAmpTaken + 12 end

			if target:getVocation():getId() == 16 and not SuperPromotions.procGuard and attacker ~= target and isOutsidePz(target) and (defState.cds["cls_bastion_hit"] or 0) <= nowMs then
				local tPos = target:getPosition()
				local aPos = attacker:getPosition()
				if tPos.z == aPos.z and tPos:getDistance(aPos) <= 2 then
					defState.cds["cls_bastion_hit"] = nowMs + 2500
					SuperPromotions.addClassResource(target, "bastion", 1, 3, 14000, "Carga de Bastiao", "charge")
				end
			end
			if dmgAmpTaken > 0 then
				local ampFactor = 1 + (dmgAmpTaken / 100)
				if damagePrimary > 0 then damagePrimary = math.floor(damagePrimary * ampFactor) end
				if damageSecondary > 0 then damageSecondary = math.floor(damageSecondary * ampFactor) end
			end

			if not SuperPromotions.procGuard and attacker ~= target and (damagePrimary + damageSecondary) > 0 then
				local incoming = damagePrimary + damageSecondary
				local maxHp = math.max(1, target:getMaxHealth())
				local curHp = target:getHealth()
				local tGuid = target:getGuid()

				if stats.mechanics then
					local firedDefBarrier, firedCounter, firedMsAbsorb = false, false, false
					for i = 1, #stats.mechanics do
						local m = stats.mechanics[i]
						if m.kind == "last_stand" then
							local nextHp = curHp - incoming
							if incoming >= math.floor(maxHp * 0.12) and nextHp <= math.floor(maxHp * ((m.thresholdPct or 28) / 100)) then
								if (SuperPromotions.lastStandCds[tGuid] or 0) <= nowMs then
									local icd = m.icdMs or 50000
									SuperPromotions.lastStandCds[tGuid] = nowMs + icd
									local mitFactor = 1 - ((m.hitMitigatePct or 35) / 100)
									if damagePrimary > 0 then damagePrimary = math.max(1, math.floor(damagePrimary * mitFactor)) end
									if damageSecondary > 0 then damageSecondary = math.max(1, math.floor(damageSecondary * mitFactor)) end
									if m.cleanse then
										target:removeCondition(CONDITION_PARALYZE)
										target:removeCondition(CONDITION_BLEEDING)
									end
									grantBarrier(target, math.floor(maxHp * ((m.barrierPct or 12) / 100)), 4500)
									target:getPosition():sendMagicEffect(m.effect or CONST_ME_HOLYAREA)
									local meta = getMechMeta(stats, m)
									sendAffinityHudBuff(target, { k = "last_stand", name = (meta and meta.power) or "Último Recurso", info = string.format("-%d%% Dano (Recarga)", m.hitMitigatePct or 35), dur = icd, cat = "def" })
								end
							end
						elseif m.kind == "mana_shield_absorb" and not firedMsAbsorb and target:hasCondition(CONDITION_MANASHIELD) and target:getMana() > 0 then
							local cdKey = "ms_absorb:" .. (m.id or tostring(i))
							if (defState.cds[cdKey] or 0) <= nowMs then
								local icd = m.icdMs or 2500
								defState.cds[cdKey] = nowMs + icd
								local infoTxt = "Mana Shield"
								if m.manaRestore and m.manaRestore > 0 then
									target:addMana(m.manaRestore)
									infoTxt = "+" .. m.manaRestore .. " MP"
								end
								if m.healHpPct and m.healHpPct > 0 then
									local hAmt = math.max(25, math.floor(maxHp * (m.healHpPct / 100)))
									target:addHealth(hAmt)
									infoTxt = "+" .. hAmt .. " HP"
								end
								if m.convertBarrierPct and m.convertBarrierPct > 0 then
									grantBarrier(target, math.floor(maxHp * (m.convertBarrierPct / 100)), 4000)
									infoTxt = "Barreira"
								end
								if m.effect then target:getPosition():sendMagicEffect(m.effect) end
								firedMsAbsorb = true
								local meta = getMechMeta(stats, m)
								sendAffinityHudBuff(target, { k = cdKey, name = (meta and meta.power) or "Égide Arcana", info = infoTxt, dur = icd, cat = "def" })
							end
						elseif m.kind == "barrier" and m.trigger == "on_hurt" and not firedDefBarrier then
							local cdKey = "barrier:" .. (m.id or "hurt")
							if (defState.cds[cdKey] or 0) <= nowMs and incoming >= math.floor(maxHp * ((m.minHitPct or 3) / 100)) then
								if grantBarrier(target, math.floor(maxHp * ((m.pctMaxHp or 8) / 100)), m.durationMs or 4500) > 0 then
									defState.cds[cdKey] = nowMs + (m.icdMs or 8000)
									target:getPosition():sendMagicEffect(m.effect or CONST_ME_MAGIC_BLUE)
									firedDefBarrier = true
								end
							end
						elseif m.kind == "shield_counter" and not firedCounter and typePrimary == COMBAT_PHYSICALDAMAGE then
							local cdKey = "shield_cnt:" .. (m.id or tostring(i))
							if (defState.cds[cdKey] or 0) <= nowMs then
								local tPos = target:getPosition()
								local aPos = attacker:getPosition()
								if tPos.z == aPos.z and tPos:getDistance(aPos) <= 2 then
									local icd = m.icdMs or 2200
									defState.cds[cdKey] = nowMs + icd
									local scDmg = math.floor((m.baseDmg or 55) + getScaleStatValue(target, m.scaleStat or "shielding") * (m.scaleMult or 2.2))
									if isPvP then scDmg = math.max(1, math.floor(scDmg * 0.5)) end
									addEvent(triggerEchoStrike, 1, tid, attacker:getId(), scDmg, m.dmgType or COMBAT_HOLYDAMAGE, m.effect or CONST_ME_HOLYDAMAGE)
									if m.applySlow then
										applyAffinitySlow(attacker, 25, 2200, CONST_ME_ICETORNADO)
									end
									if m.healSelf and m.healSelf > 0 then
										target:addHealth(m.healSelf)
									end
									firedCounter = true
									local meta = getMechMeta(stats, m)
									sendAffinityHudBuff(target, { k = cdKey, name = (meta and meta.power) or "Contra-Ataque", info = scDmg .. " Dano", dur = icd, cat = "def" })
								end
							end
						elseif m.kind == "charge" and m.trigger == "hurt" then
							handleChargeMechanic(target, defState, m, nowMs, attacker, isPvP)
						elseif m.kind == "vital_leech_proc" and m.trigger == "hurt" then
							local cdKey = "vital_hurt:" .. (m.id or tostring(i))
							if (defState.cds[cdKey] or 0) <= nowMs and math.random(1, 100) <= (m.chance or 25) then
								if (curHp / maxHp) * 100 <= (m.hpBelowPct or 100) then
									local icd = m.icdMs or 2500
									defState.cds[cdKey] = nowMs + icd
									local infoParts = {}
									if m.healPctMaxHp and m.healPctMaxHp > 0 then
										local hAmt = math.max(25, math.floor(maxHp * (m.healPctMaxHp / 100)))
										target:addHealth(hAmt)
										infoParts[#infoParts + 1] = "+" .. hAmt .. " HP"
									end
									if m.manaPctMaxMana and m.manaPctMaxMana > 0 then
										local mAmt = math.max(20, math.floor(target:getMaxMana() * (m.manaPctMaxMana / 100)))
										target:addMana(mAmt)
										infoParts[#infoParts + 1] = "+" .. mAmt .. " MP"
									end
									local meta = getMechMeta(stats, m)
									sendAffinityHudBuff(target, { k = cdKey, name = (meta and meta.power) or "Sifão Vital", info = table.concat(infoParts, " "), dur = icd, cat = "heal" })
								end
							end
						end
					end
				end

				local totalReflect = stats.reflectPct or 0
				if target:getStorageValue(stStorage.ironStanceUntil) >= now then totalReflect = totalReflect + 6 end
				if target:getStorageValue(stStorage.templarCitadelUntil) >= now then totalReflect = totalReflect + 8 end

				if totalReflect > 0 and typePrimary == COMBAT_PHYSICALDAMAGE and damagePrimary > 0 then
					local effReflect = math.min(caps.reflectTotalMax, totalReflect)
					local reflectDmg = math.floor(damagePrimary * (effReflect / 100))
					local reflectCap = math.max(50, math.floor(maxHp * 0.15))
					reflectDmg = math.min(reflectCap, reflectDmg)
					if isPvP then
						reflectDmg = math.max(1, math.floor(reflectDmg * 0.5))
					end
					local tPos = target:getPosition()
					local aPos = attacker:getPosition()
					if reflectDmg > 0 and tPos.z == aPos.z and tPos:getDistance(aPos) <= 2 then
						safeCombatHealth(tid, attacker, COMBAT_HOLYDAMAGE, -reflectDmg, -reflectDmg, CONST_ME_HOLYDAMAGE)
					end
				end
			end
		end
	end

	return typePrimary, damagePrimary, typeSecondary, damageSecondary, colorPrimary, colorSecondary
end

function SuperPromotions.getLookAffinityText(viewer, item)
	if not viewer or not item or not SuperPromotions.isSuperPromoted(viewer) then
		return nil
	end
	local canonicalId = SuperPromotions.resolveAffinityId(item:getId())
	local entry = SuperPromotions.AFFINITY_ITEMS[canonicalId]
	if not entry then
		return nil
	end
	local vocId = viewer:getVocation():getId()
	local aff = entry[vocId]
	if aff then
		SuperPromotions.recordAffinityDiscovery(viewer, canonicalId, vocId, aff.power)
		local classInfo = SuperPromotions.CLASSES[vocId]
		return string.format("\n[Afinidade Oculta - %s]: %s\n%s", classInfo.name, aff.power, aff.desc)
	end
	return "\n[Afinidade Oculta]: Este item sela uma ressonância destinada a outra Ascensão."
end

local RESET_STORAGE_KEYS = {
	650000, 650001, 650002, 650003, 650004, 650005,
	650011, 650012, 650013, 650014, 650015, 650016,
	650017, 650018, 650019, 650020, 650021, 650022,
	650023, 650024, 650025, 650026, 650027, 650028
}

function SuperPromotions.adminResetPlayer(targetName, requestedBy)
	if type(targetName) ~= "string" or targetName == "" then
		return false
	end

	local target = Player(targetName)
	if target and target:isPlayer() then
		local guid = target:getGuid()
		local st = SuperPromotions.config.storages
		local wasInArena = (target:getStorageValue(st.inArena) == 1) or isPositionInArenaRegion(target:getPosition())

		releaseArenasOwnedBy(guid)
		if wasInArena then
			local tPos = getSafeTemplePos(target)
			target:teleportTo(tPos)
			tPos:sendMagicEffect(CONST_ME_TELEPORT)
		end

		for i = 1, #RESET_STORAGE_KEYS do
			target:setStorageValue(RESET_STORAGE_KEYS[i], -1)
		end
		if target.removeAchievement then
			target:removeAchievement("Ascension Challenger")
			target:removeAchievement("Ascended Sovereign")
		end

		local oldVocId = target:getVocation():getId()
		local classInfo = SuperPromotions.CLASSES[oldVocId]
		local revertedName = nil
		if classInfo and classInfo.parentVocId then
			local baseVoc = Vocation(classInfo.parentVocId)
			if baseVoc then
				target:setVocation(baseVoc)
				revertedName = baseVoc:getName()
			end
		end

		SuperPromotions.sanitizePlayerQuestItems(target)
		clearAffinityConditions(target)
		local pid = target:getId()
		SuperPromotions.activeSignatures[pid] = nil
		SuperPromotions.playerStats[pid] = nil
		SuperPromotions.combatState[pid] = nil
		SuperPromotions.lastStandCds[guid] = nil
		clearAffinityConditions(target)
		clearTemporaryAffinityConditions(target)

		if SuperPromotions.syncAffinity then
			SuperPromotions.syncAffinity(target)
		end
		if SuperPromotions.syncClientVocation then
			SuperPromotions.syncClientVocation(target)
		end
		if SuperPromotions.sendAffinityHudReset then
			SuperPromotions.sendAffinityHudReset(target)
		end

		target:getPosition():sendMagicEffect(CONST_ME_POFF)
		if revertedName then
			target:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format(
				"[Painel Admin] Sua Super Promoção foi resetada para %s e todo o progresso da jornada foi limpo. Você já pode falar novamente com Archon Aurelius!",
				revertedName
			))
		else
			target:sendTextMessage(MESSAGE_EVENT_ADVANCE,
				"[Painel Admin] Todo o seu progresso da jornada de Super Promoção foi resetado. Você já pode reiniciar a missão com Archon Aurelius!")
		end
		target:save()
		print(string.format("[SuperPromotions] Reset administrativo aplicado AO VIVO em '%s' por '%s'.", target:getName(), tostring(requestedBy or "Admin")))
		return true
	end

	-- Fallback caso o jogador tenha deslogado antes do polling de 10s
	local rowId = db.storeQuery(string.format(
		"SELECT `id`, `vocation`, `posx`, `posy`, `posz` FROM `players` WHERE `name` = %s LIMIT 1;",
		db.escapeString(targetName)
	))
	if rowId == false then
		return false
	end
	local guid = result.getDataInt(rowId, "id")
	local vocId = result.getDataInt(rowId, "vocation")
	local px = result.getDataInt(rowId, "posx")
	local py = result.getDataInt(rowId, "posy")
	local pz = result.getDataInt(rowId, "posz")
	result.free(rowId)

	local classInfo = SuperPromotions.CLASSES[vocId]
	if classInfo and classInfo.parentVocId then
		db.query(string.format("UPDATE `players` SET `vocation` = %d WHERE `id` = %d;", classInfo.parentVocId, guid))
	end
	if px >= 28050 and py >= 28050 and pz == 7 then
		db.query(string.format("UPDATE `players` SET `posx` = 0, `posy` = 0, `posz` = 0 WHERE `id` = %d;", guid))
	end
	db.query(string.format("DELETE FROM `player_storage` WHERE `player_id` = %d AND `key` BETWEEN 650000 AND 650019;", guid))
	print(string.format("[SuperPromotions] Reset administrativo aplicado via DB em '%s' (GUID %d) por '%s'.", targetName, guid, tostring(requestedBy or "Admin")))
	return true
end
