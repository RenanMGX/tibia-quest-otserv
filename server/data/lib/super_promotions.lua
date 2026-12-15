-- Sistema Central de Super Promocoes, Jornada e Afinidade Oculta
-- Codificacao obrigatoria: ISO-8859-1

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
		infernoPhoenixUntil = 650021,
		voidPactUntil = 650022,
		terraSanctuaryUntil = 650023,
		frostArmorUntil = 650024,
		holyValorUntil = 650025,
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
		archetype = "Piromante Explosivo",
		shortDesc = "Burst Fire/Energy, criticos magicos e regen elevado de mana.",
		spells = {
			"exevo max flam (Infernal Cataclysm - Lvl 400)",
			"utamo gran flam (Pyre Overdrive - Lvl 420)"
		}
	},
	[12] = {
		id = 12,
		name = "Void Sorcerer",
		parentVocId = 5,
		parentName = "Master Sorcerer",
		baseVocId = 1,
		archetype = "Arcanista Sombrio",
		shortDesc = "Dano Death/Energy, sifao de mana e mitigacao arcana.",
		spells = {
			"exevo max mort (Abyssal Singularity - Lvl 400)",
			"utamo gran vita (Aegis of the Void - Lvl 420)"
		}
	},
	[13] = {
		id = 13,
		name = "Terra Druid",
		parentVocId = 6,
		parentName = "Elder Druid",
		baseVocId = 2,
		archetype = "Guardiao Vital",
		shortDesc = "Cura suprema em grupo, purificacao e controle Earth.",
		spells = {
			"exura max sio (Sanctuary Bloom - Lvl 400)",
			"exevo max tera (Verdant Tempest - Lvl 420)"
		}
	},
	[14] = {
		id = 14,
		name = "Frost Druid",
		parentVocId = 6,
		parentName = "Elder Druid",
		baseVocId = 2,
		archetype = "Soberano Criogenico",
		shortDesc = "Alto DPS em Ice pura, slow glacial e mobilidade superior.",
		spells = {
			"exevo max frigo (Glacial Shatter - Lvl 400)",
			"utani gran frigo (Permafrost Surge - Lvl 420)"
		}
	},
	[15] = {
		id = 15,
		name = "Holy Paladin",
		parentVocId = 7,
		parentName = "Royal Paladin",
		baseVocId = 3,
		archetype = "Atirador Sagrado",
		shortDesc = "Precisao letal a distancia, proc Holy e criticos altos.",
		spells = {
			"exevo max san (Judgement Volley - Lvl 400)",
			"utito gran san (Radiant Focus - Lvl 420)"
		}
	},
	[16] = {
		id = 16,
		name = "Iron Paladin",
		parentVocId = 7,
		parentName = "Royal Paladin",
		baseVocId = 3,
		archetype = "Sentinela Blindada",
		shortDesc = "Off-tank hibrido para box, mais HP/defesa e sustain.",
		spells = {
			"exura max san (Aegis Benediction - Lvl 400)",
			"exori max con (Sanctified Spearstorm - Lvl 420)"
		}
	},
	[17] = {
		id = 17,
		name = "Blood Knight",
		parentVocId = 8,
		parentName = "Elite Knight",
		baseVocId = 4,
		archetype = "Brutamontes de Execucao",
		shortDesc = "DPS fisico brutal, cleave amplo e bonus contra feridos.",
		spells = {
			"exori max (Cataclysmic Cleave - Lvl 400)",
			"utito gran tempo (Warlord Frenzy - Lvl 420)"
		}
	},
	[18] = {
		id = 18,
		name = "Templar Knight",
		parentVocId = 8,
		parentName = "Elite Knight",
		baseVocId = 4,
		archetype = "Muralha Sagrada",
		shortDesc = "Tanque supremo de grupo, HP massivo, taunt e contra-ataque.",
		spells = {
			"exeta gran res (Iron Bastion - Lvl 400)",
			"exori max shield (Sovereign Retribution - Lvl 420)"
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
	reductionEquipMax = 28,
	reductionTotalMax = 40,
	lowHpDefMax = 14,
	boxDefMax = 10,
	manaShieldEffMax = 25,
	elemResMax = 12,
	dodgeMax = 12,
	reflectMax = 20,
	reflectTotalMax = 28,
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
	[11] = { firePct = 8, energyPct = 4 },                 -- Inferno Sorcerer
	[12] = { deathPct = 7, energyPct = 4, siphonManaPct = 2 }, -- Void Sorcerer
	[13] = { healAmpPct = 15, earthPct = 6 },               -- Terra Druid
	[14] = { icePct = 10 },                                 -- Frost Druid
	[15] = { holyProcPct = 6 },                             -- Holy Paladin
	[16] = { reductionPct = 8, healAmpPct = 8 },            -- Iron Paladin
	[17] = { executePct = 12 },                             -- Blood Knight
	[18] = { reductionPct = 10, reflectPct = 6 }            -- Templar Knight
}

-- Tabela modular centralizada de Afinidade Oculta (todos os slots equipaveis, foco endgame Lvl 350-400+).
-- Cada item libera um poder UNICO e tematico para 1 ou 2 super classes, visivel no onLook apenas para Super Promovidos.
SuperPromotions.AFFINITY_ITEMS = {
	-- === WANDS & RODS ===
	[30692] = { -- Wand of Destruction
		[11] = {
			power = "Forja da Supernova",
			desc = "+2 ML, +5% Fogo e 4 acertos acumulam Carga Solar que explode em chamas 3x3 (ICD 4.5s)",
			stats = { ml = 2, firePct = 5 },
			mechanics = {
				{ kind = "charge", id = "wand_dest_11", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 4500, climaxType = "area_burst", dmgType = COMBAT_FIREDAMAGE, baseDmg = 130, scaleStat = "ml", scaleMult = 1.6, effect = CONST_ME_FIREAREA }
			}
		},
		[12] = {
			power = "Singularidade Destruidora",
			desc = "+2 ML, +5% Morte e 22% chance de Eco Entrópico (42% do dano em Death após 160ms, ICD 2.4s)",
			stats = { ml = 2, deathPct = 5 },
			mechanics = {
				{ kind = "echo_strike", id = "wand_dest_12", chance = 22, pctOfHit = 0.42, dmgType = COMBAT_DEATHDAMAGE, delayMs = 160, icdMs = 2400, maxDmg = 480, effect = CONST_ME_MORTAREA, distEffect = CONST_ANI_DEATH }
			}
		}
	},
	[18409] = { -- Wand of Everblazing
		[11] = {
			power = "Labareda Perpétua",
			desc = "+1 ML, 18% Queimadura (75/tick) e atingir alvos queimando detona Brasa (+26% Fire extra, ICD 1.8s)",
			stats = { ml = 1, burnChance = 18, burnDmg = 75 },
			mechanics = {
				{ kind = "cond_exploit", id = "everblazing_11", requires = "fire", dmgType = COMBAT_FIREDAMAGE, pctOfHit = 0.26, baseBonus = 55, maxDmg = 430, effect = CONST_ME_HITBYFIRE, icdMs = 1800 }
			}
		}
	},
	[18390] = { -- Wand of Defiance
		[11] = {
			power = "Centelha Rebelde",
			desc = "+1 ML, +5% Energia, +6% dano com Mana >=70% e 14% Descarga em Cadeia (+80 em até 2 alvos)",
			stats = { ml = 1, energyPct = 5, highManaDmgPct = 6, chainShockChance = 14, chainShockDmg = 80 }
		},
		[12] = {
			power = "Fagulha Subversiva",
			desc = "+1 ML, +4% Energia, 10% Cadeia Elétrica (+65) e ataques abaixo de 55% Mana reembolsam 45 Mana (ICD 2.2s)",
			stats = { ml = 1, energyPct = 4, chainShockChance = 10, chainShockDmg = 65 },
			mechanics = {
				{ kind = "mana_refund", id = "defiance_12", trigger = "attack", maxManaBelowPct = 55, refundMana = 45, icdMs = 2200, effect = CONST_ME_ENERGYHIT }
			}
		}
	},
	[8910] = { -- Underworld Rod
		[12] = {
			power = "Toque do Submundo",
			desc = "+2 ML, 16% Maldição (70/tick), +9% dano vs alvos com DoT e explode maldições restaurando Mana (ICD 1.8s)",
			stats = { ml = 2, dotAmpPct = 9, curseChance = 16, curseDmg = 70 },
			mechanics = {
				{ kind = "cond_exploit", id = "underworld_12", requires = "curse", dmgType = COMBAT_DEATHDAMAGE, pctOfHit = 0.24, baseBonus = 50, maxDmg = 390, manaPct = 0.20, effect = CONST_ME_MORTAREA, icdMs = 1800 }
			}
		},
		[13] = {
			power = "Raízes Necróticas",
			desc = "+1 ML, +5% Terra, 12% Veneno (60/tick) e abates drenam 140 HP e 110 Mana (ICD 1.5s)",
			stats = { ml = 1, earthPct = 5, poisonChance = 12, poisonDmg = 60, killHealHp = 140, killHealMana = 110 }
		}
	},
	[30693] = { -- Rod of Destruction
		[13] = {
			power = "Erupção Telúrica",
			desc = "+2 ML, +5% Terra, 12% Veneno (65/tick) e atingir alvos envenenados detona Esporos 3x3 (ICD 1.8s)",
			stats = { ml = 2, earthPct = 5, poisonChance = 12, poisonDmg = 65 },
			mechanics = {
				{ kind = "cond_exploit", id = "rod_dest_13", requires = "poison", dmgType = COMBAT_EARTHDAMAGE, pctOfHit = 0.24, baseBonus = 50, maxDmg = 410, splashRadius = 1, effect = CONST_ME_GREEN_RINGS, icdMs = 1800 }
			}
		},
		[14] = {
			power = "Zero Absoluto",
			desc = "+2 ML, +5% Gelo, 18% Lentidão (-32%) e golpes em alvos lentos causam Estilhaço Glacial (+28%, ICD 1.8s)",
			stats = { ml = 2, icePct = 5, frostSlowChance = 18, frostSlowPct = 32 },
			mechanics = {
				{ kind = "cond_exploit", id = "rod_dest_14", requires = "slow", dmgType = COMBAT_ICEDAMAGE, pctOfHit = 0.28, baseBonus = 55, maxDmg = 440, effect = CONST_ME_ICEATTACK, icdMs = 1800 }
			}
		}
	},
	[18411] = { -- Muck Rod
		[13] = {
			power = "Lodo Restaurador",
			desc = "+1 ML, 16% Veneno (65/tick) e rupturas em alvos envenenados curam 35% do bônus em HP (ICD 1.8s)",
			stats = { ml = 1, poisonChance = 16, poisonDmg = 65 },
			mechanics = {
				{ kind = "cond_exploit", id = "muck_13", requires = "poison", dmgType = COMBAT_EARTHDAMAGE, pctOfHit = 0.22, baseBonus = 45, maxDmg = 360, healPct = 0.35, effect = CONST_ME_GREEN_RINGS, icdMs = 1800 }
			}
		}
	},
	[18412] = { -- Glacial Rod
		[14] = {
			power = "Estalactite Perfurante",
			desc = "+1 ML, +5% Gelo e a cada 3 golpes diretos dispara Lança Criogênica concentrada no alvo (ICD 4s)",
			stats = { ml = 1, icePct = 5 },
			mechanics = {
				{ kind = "charge", id = "glacial_rod_14", trigger = "hit", maxStacks = 3, stackIcdMs = 750, durationMs = 6000, climaxIcdMs = 4000, climaxType = "burst", dmgType = COMBAT_ICEDAMAGE, baseDmg = 140, scaleStat = "ml", scaleMult = 1.7, effect = CONST_ME_ICETORNADO, distEffect = CONST_ANI_ICE }
			}
		}
	},
	[32417] = { -- Falcon Wand
		[11] = {
			power = "Voo da Fênix",
			desc = "+2 ML, +4% Crit Chance, Marca Solar (+8% vuln Fire 4s) e 20% chance de Eco em Fogo (40% após 160ms)",
			stats = { ml = 2, critChance = 4 },
			mechanics = {
				{ kind = "elemental_mark", id = "fwand_11", markKind = "fire", bonusPct = 8, durationSec = 4, icdMs = 3500, effect = CONST_ME_HITBYFIRE },
				{ kind = "echo_strike", id = "fwand_echo_11", chance = 20, pctOfHit = 0.40, dmgType = COMBAT_FIREDAMAGE, delayMs = 160, icdMs = 2400, maxDmg = 460, effect = CONST_ME_FIREATTACK, distEffect = CONST_ANI_FIRE }
			}
		},
		[12] = {
			power = "Olhar Crepuscular",
			desc = "+2 ML, +3% Sifão de Mana e 4 acertos sombrios geram Barreira Etérea de 9% Max HP por 4.5s",
			stats = { ml = 2, siphonManaPct = 3 },
			mechanics = {
				{ kind = "charge", id = "fwand_12", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 5000, climaxType = "barrier", barrierPct = 9, effect = CONST_ME_MORTAREA }
			}
		}
	},
	[32416] = { -- Falcon Rod
		[13] = {
			power = "Asas do Santuário",
			desc = "+2 ML, +8% Cura e magias de cura disparam Pulso Vital no aliado mais ferido em 4 SQMs (ICD 4s)",
			stats = { ml = 2, healAmpPct = 8 },
			mechanics = {
				{ kind = "ally_pulse", id = "frod_13", trigger = "heal", radius = 4, healBase = 135, scaleStat = "ml", scaleMult = 1.6, soloFactor = 0.5, icdMs = 4000, effect = CONST_ME_MAGIC_GREEN }
			}
		},
		[14] = {
			power = "Correntes Árticas",
			desc = "+2 ML, +6% Gelo, +8% dano à distância (>=4 SQMs) e 20% Eco Criogênico (38% dano em Ice)",
			stats = { ml = 2, icePct = 6, sniperPct = 8 },
			mechanics = {
				{ kind = "echo_strike", id = "frod_14", chance = 20, pctOfHit = 0.38, dmgType = COMBAT_ICEDAMAGE, delayMs = 160, icdMs = 2400, maxDmg = 450, effect = CONST_ME_ICEATTACK, distEffect = CONST_ANI_SMALLICE }
			}
		}
	},
	[29005] = { -- Dream Blossom Staff
		[13] = {
			power = "Pólen Onírico",
			desc = "+1 ML, +6% Cura e a cada 3 curas dispara Pulso de Pétalas curando aliado e restaurando 80 Mana",
			stats = { ml = 1, healAmpPct = 6 },
			mechanics = {
				{ kind = "charge", id = "blossom_13", trigger = "heal", maxStacks = 3, stackIcdMs = 900, durationMs = 8000, climaxIcdMs = 4500, climaxType = "heal_pulse", baseDmg = 150, scaleStat = "ml", scaleMult = 1.6, manaAmt = 80, effect = CONST_ME_MAGIC_GREEN }
			}
		},
		[14] = {
			power = "Orvalho de Inverno",
			desc = "+1 ML, +5% Gelo, +15 Velocidade, 14% Lentidão e 20% Eco Onírico (35% em Ice após 160ms)",
			stats = { ml = 1, icePct = 5, speed = 15, frostSlowChance = 14, frostSlowPct = 28 },
			mechanics = {
				{ kind = "echo_strike", id = "blossom_14", chance = 20, pctOfHit = 0.35, dmgType = COMBAT_ICEDAMAGE, delayMs = 160, icdMs = 2500, maxDmg = 410, effect = CONST_ME_ICETORNADO }
			}
		}
	},
	[32522] = { -- Deepling Ceremonial Dagger
		[14] = {
			power = "Ritual das Profundezas",
			desc = "+1 ML, +7% dano à distância (>=4 SQMs), +3% Mana Leech e Marca Glacial (+8% vuln Ice 4s)",
			stats = { ml = 1, sniperPct = 7, manaLeech = 3 },
			mechanics = {
				{ kind = "elemental_mark", id = "deepling_14", markKind = "ice", bonusPct = 8, durationSec = 4, icdMs = 3500, effect = CONST_ME_ICEATTACK }
			}
		},
		[12] = {
			power = "Adaga Ritualística",
			desc = "+2 ML, +5% Morte, +2% Sifão de Mana, +10% dano com Mana >=70% e 12% Maldição (65/tick)",
			stats = { ml = 2, deathPct = 5, siphonManaPct = 2, highManaDmgPct = 10, curseChance = 12, curseDmg = 65 }
		}
	},
	[25422] = { -- Ferumbras' Staff
		[11] = {
			power = "Cetro do Cataclismo",
			desc = "+3 ML, +10% Crit Dano e +9% dano quando Mana >=70% (Pacto: +3% dano sofrido)",
			stats = { ml = 3, critDamage = 10, highManaDmgPct = 9, berserkTakenPct = 3 }
		},
		[12] = {
			power = "Domínio do Arquimago",
			desc = "+3 ML, +5% Morte e a cada 3 golpes diretos libera Surto Arcano (+5% Max Mana, ICD 5s)",
			stats = { ml = 3, deathPct = 5 },
			mechanics = {
				{ kind = "charge", id = "ferustaff_12", trigger = "hit", maxStacks = 3, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 5000, climaxType = "mana_surge", manaPct = 5, effect = CONST_ME_MAGIC_BLUE }
			}
		}
	},

	[2186] = { -- Moonlight Rod
		[13] = {
			power = "Seiva do Luar",
			desc = "+1 ML, +5% Terra, 14% Veneno (55/tick) e ataques regeneram 35 de Mana ao acertar (ICD 2.4s)",
			stats = { ml = 1, earthPct = 5, poisonChance = 14, poisonDmg = 55 },
			mechanics = {
				{ kind = "mana_refund", id = "moonrod_13", trigger = "attack", refundMana = 35, icdMs = 2400 }
			}
		},
		[14] = {
			power = "Orvalho Lunar",
			desc = "+1 ML, +4% Gelo, 15% Lentidão (26%) e ataques regeneram 35 de Mana ao acertar (ICD 2.2s)",
			stats = { ml = 1, icePct = 4, frostSlowChance = 15, frostSlowPct = 26 },
			mechanics = {
				{ kind = "mana_refund", id = "moonrod_14", trigger = "attack", refundMana = 35, icdMs = 2200 }
			}
		}
	},
	[8920] = { -- Wand of Starstorm
		[11] = {
			power = "Fagulha Estelar",
			desc = "+2 ML, +5% Energia, 12% Cadeia Elétrica (+65) e +6% dano enquanto Mana >=70%",
			stats = { ml = 2, energyPct = 5, chainShockChance = 12, chainShockDmg = 65, highManaDmgPct = 6 }
		},
		[12] = {
			power = "Chuva Estelar",
			desc = "+2 ML, +5% Energia, +3% Siphon Mana e ataques restauram 40 de Mana com Mana <60% (ICD 2.4s)",
			stats = { ml = 2, energyPct = 5, siphonManaPct = 3 },
			mechanics = {
				{ kind = "mana_refund", id = "starstorm_12", trigger = "attack", maxManaBelowPct = 60, refundMana = 40, icdMs = 2400 }
			}
		}
	},
	[29060] = { -- Wand of Darkness
		[11] = {
			power = "Chama Profana",
			desc = "+2 ML, +5% Fogo e acertos em alvos queimando invocam Eco Sombrio de Morte (ICD 2.6s)",
			stats = { ml = 2, firePct = 5 },
			mechanics = {
				{ kind = "cond_exploit", id = "wanddark_11", requires = "fire", dmgType = COMBAT_DEATHDAMAGE, pctOfHit = 0.24, baseBonus = 50, maxDmg = 400, effect = CONST_ME_MORTAREA, icdMs = 2600 }
			}
		},
		[12] = {
			power = "Eclipse da Destruição",
			desc = "+2 ML, +6% Morte, +5% Execução (HP <=30%) e 12% Maldição Sombria (60/tick)",
			stats = { ml = 2, deathPct = 6, executePct = 5, curseChance = 12, curseDmg = 60 }
		}
	},
	[32523] = { -- Deepling Fork
		[13] = {
			power = "Maré Abissal",
			desc = "+2 ML, +5% Cura e conjurar curas gera Barreira Sismomarítima de 7% Max HP (ICD 8s)",
			stats = { ml = 2, healAmpPct = 5 },
			mechanics = {
				{ kind = "barrier", id = "deepfork_13", trigger = "on_heal", pctMaxHp = 7, durationMs = 4500, icdMs = 8000 }
			}
		},
		[14] = {
			power = "Tridente dos Mares",
			desc = "+2 ML, +6% Gelo, +5% dano à distância (>=4 SQMs) e +7% Resistência a Gelo",
			stats = { ml = 2, icePct = 6, sniperPct = 5, iceResPct = 7 }
		}
	},

	-- === ESCUDOS & SPELLBOOKS ===
	[22424] = { -- Umbral Master Spellbook
		[11] = {
			power = "Grimório da Pira",
			desc = "+2 ML, +8% Eficiência de Mana Shield e feitiços/ataques reembolsam 55 Mana (ICD 2.2s)",
			stats = { ml = 2, manaShieldEffPct = 8 },
			mechanics = {
				{ kind = "mana_refund", id = "umbral_sb_11", trigger = "attack", refundMana = 55, icdMs = 2200, effect = CONST_ME_MAGIC_BLUE }
			}
		},
		[13] = {
			power = "Códice da Vida",
			desc = "+2 ML, +7% Cura e lançar curas concede Barreira Silvestre de 7% Max HP por 4.5s (ICD 8s)",
			stats = { ml = 2, healAmpPct = 7 },
			mechanics = {
				{ kind = "barrier", id = "umbral_sb_13", trigger = "on_heal", pctMaxHp = 7, durationMs = 4500, icdMs = 8000, effect = CONST_ME_MAGIC_GREEN }
			}
		}
	},
	[8918] = { -- Spellbook of Dark Mysteries
		[12] = {
			power = "Páginas Proibidas",
			desc = "+2 ML, +10% Eficiência de Mana Shield e golpes recebidos sob Utamo Vita restauram 45 Mana (ICD 2.5s)",
			stats = { ml = 2, manaShieldEffPct = 10 },
			mechanics = {
				{ kind = "mana_shield_absorb", id = "dark_myst_12", manaRestore = 45, icdMs = 2500, effect = CONST_ME_LOSEENERGY }
			}
		}
	},
	[12647] = { -- Snake God's Wristguard
		[13] = {
			power = "Bracelete Ofídico",
			desc = "+1 ML, +9% dano contra alvos afetados por DoT e 16% Veneno (65/tick)",
			stats = { ml = 1, dotAmpPct = 9, poisonChance = 16, poisonDmg = 65 }
		},
		[14] = {
			power = "Escama Criogênica",
			desc = "+1 ML, +8% Eficiência de Mana Shield e impactos sob Utamo Vita geram Barreira de 6% Max HP (ICD 3s)",
			stats = { ml = 1, manaShieldEffPct = 8 },
			mechanics = {
				{ kind = "mana_shield_absorb", id = "snake_wrist_14", convertBarrierPct = 6, icdMs = 3000, effect = CONST_ME_ICEATTACK }
			}
		}
	},
	[16112] = { -- Spellbook of Ancient Arcana
		[11] = {
			power = "Tomo Primordial",
			desc = "+2 ML, +6% Fogo e +8% dano enquanto Mana >=70%",
			stats = { ml = 2, firePct = 6, highManaDmgPct = 8 }
		},
		[12] = {
			power = "Cifra do Abismo",
			desc = "+2 ML, +8% Eficiência de Mana Shield e impactos sob Utamo Vita regeneram 3% Max HP (ICD 2.8s)",
			stats = { ml = 2, manaShieldEffPct = 8 },
			mechanics = {
				{ kind = "mana_shield_absorb", id = "ancient_arc_12", healHpPct = 3, icdMs = 2800, effect = CONST_ME_MAGIC_BLUE }
			}
		}
	},
	[18401] = { -- Spellbook of Vigilance
		[13] = {
			power = "Vigília da Clareira",
			desc = "+1 ML, +4% Redução de Dano e 3 magias de cura acumulam Barreira Silvestre de 9% Max HP",
			stats = { ml = 1, reductionPct = 4 },
			mechanics = {
				{ kind = "charge", id = "vigilance_13", trigger = "heal", maxStacks = 3, stackIcdMs = 900, durationMs = 8000, climaxIcdMs = 6000, climaxType = "barrier", barrierPct = 9, effect = CONST_ME_MAGIC_GREEN }
			}
		},
		[14] = {
			power = "Vigília Glacial",
			desc = "+1 ML, +8% Defesa HP Baixo (<=45%) e golpes fortes (>=4% HP) ativam Barreira de 8% Max HP (ICD 8s)",
			stats = { ml = 1, lowHpDefPct = 8 },
			mechanics = {
				{ kind = "barrier", id = "vigilance_14", trigger = "on_hurt", minHitPct = 4, pctMaxHp = 8, durationMs = 4500, icdMs = 8000, effect = CONST_ME_ICETORNADO }
			}
		}
	},
	[29004] = { -- Wooden Spellbook
		[13] = {
			power = "Grimório de Cerne",
			desc = "+2 ML, +8% Cura, +4% Redução em Box (<=1 SQM) e golpes diretos curam aliado próximo (ICD 4.5s)",
			stats = { ml = 2, healAmpPct = 8, boxDefPct = 4 },
			mechanics = {
				{ kind = "ally_pulse", id = "wooden_sb_13", trigger = "hit", radius = 4, healBase = 110, scaleStat = "ml", scaleMult = 1.4, soloFactor = 0.5, icdMs = 4500, effect = CONST_ME_MAGIC_GREEN }
			}
		}
	},
	[15413] = { -- Ornate Shield
		[16] = {
			power = "Muralha Ornamentada",
			desc = "+3 Shielding, +4% Redução de Dano e golpes fortes ativam Barreira de Ferro de 8% Max HP (ICD 8s)",
			stats = { shielding = 3, reductionPct = 4 },
			mechanics = {
				{ kind = "barrier", id = "ornate_sh_16", trigger = "on_hurt", minHitPct = 4, pctMaxHp = 8, durationMs = 4500, icdMs = 8000, effect = CONST_ME_BLOCKHIT }
			}
		},
		[18] = {
			power = "Égide da Vanguarda",
			desc = "+3 Shielding, +5% Redução em Box (<=1 SQM) e 4 bloqueios geram Barreira Consagrada de 9% Max HP",
			stats = { shielding = 3, boxDefPct = 5 },
			mechanics = {
				{ kind = "charge", id = "ornate_sh_18", trigger = "hurt", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 6000, climaxType = "barrier", barrierPct = 9, effect = CONST_ME_HOLYDAMAGE }
			}
		}
	},
	[12644] = { -- Shield of Corruption
		[17] = {
			power = "Baluarte Sanguinário",
			desc = "+2 Sword, +2 Shielding, +7% dano vs alvos com DoT e 14% Sangramento (75/tick)",
			stats = { sword = 2, shielding = 2, dotAmpPct = 7, bleedChance = 14, bleedDmg = 75 }
		}
	},
	[2514] = { -- Mastermind Shield
		[18] = {
			power = "Bastião Estrategista",
			desc = "+4 Shielding, +5% Reflexão e ataques corpo a corpo sofridos ativam Contra-Golpe Holy por Shielding (ICD 2s)",
			stats = { shielding = 4, reflectPct = 5 },
			mechanics = {
				{ kind = "shield_counter", id = "mms_18", dmgType = COMBAT_HOLYDAMAGE, baseDmg = 60, scaleMult = 2.4, icdMs = 2000, effect = CONST_ME_HOLYDAMAGE }
			}
		}
	},
	[32421] = { -- Falcon Shield
		[16] = {
			power = "Broquel Sentinela",
			desc = "+3 Shielding, +4% Dano Sagrado e bloqueios corpo a corpo contra-atacam em Holy curando 95 HP (ICD 2.2s)",
			stats = { shielding = 3, holyProcPct = 4 },
			mechanics = {
				{ kind = "shield_counter", id = "fsh_16", dmgType = COMBAT_HOLYDAMAGE, baseDmg = 55, scaleMult = 2.1, healSelf = 95, icdMs = 2200, effect = CONST_ME_HOLYDAMAGE }
			}
		},
		[18] = {
			power = "Asa do Guardião",
			desc = "+3 Shielding, +8% Defesa HP Baixo e 4 golpes recebidos liberam Onda Sagrada 3x3 por Shielding",
			stats = { shielding = 3, lowHpDefPct = 8 },
			mechanics = {
				{ kind = "charge", id = "fsh_18", trigger = "hurt", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 4500, climaxType = "area_burst", dmgType = COMBAT_HOLYDAMAGE, baseDmg = 90, scaleStat = "shielding", scaleMult = 2.2, effect = CONST_ME_HOLYAREA }
			}
		}
	},
	[32422] = { -- Falcon Escutcheon
		[18] = {
			power = "Brasão Soberano",
			desc = "+4 Shielding, +5% Redução de Dano, +5% Reflexão e bloqueios disparam Contra-Golpe Holy com Slow (ICD 2.4s)",
			stats = { shielding = 4, reductionPct = 5, reflectPct = 5 },
			mechanics = {
				{ kind = "shield_counter", id = "fescut_18", dmgType = COMBAT_HOLYDAMAGE, baseDmg = 65, scaleMult = 2.5, applySlow = true, icdMs = 2400, effect = CONST_ME_HOLYAREA }
			}
		}
	},
	[30885] = { -- Gnome Shield
		[16] = {
			power = "Condutor de Cristal",
			desc = "+3 Shielding, +4% Esquiva e ao esquivar dispara Descarga Voltaica no agressor (ICD 2s)",
			stats = { shielding = 3, dodgePct = 4 },
			mechanics = {
				{ kind = "dodge_react", id = "gnomesh_16", counterDmg = 85, scaleStat = "shielding", scaleMult = 2.0, dmgType = COMBAT_ENERGYDAMAGE, icdMs = 2000, effect = CONST_ME_ENERGYHIT, distEffect = CONST_ANI_ENERGY }
			}
		},
		[18] = {
			power = "Escudo Tesla",
			desc = "+3 Shielding, +5% Redução em Box (<=1 SQM) e bloqueios melee disparam Contra-Choque Elétrico (ICD 2s)",
			stats = { shielding = 3, boxDefPct = 5 },
			mechanics = {
				{ kind = "shield_counter", id = "gnomesh_18", dmgType = COMBAT_ENERGYDAMAGE, baseDmg = 60, scaleMult = 2.3, icdMs = 2000, effect = CONST_ME_ENERGYHIT }
			}
		}
	},
	[25382] = { -- Rift Shield
		[17] = {
			power = "Aparo da Fenda",
			desc = "+3 Shielding, +4% Crit Chance e +8% dano enquanto seu HP <=50% (Pacto: +4% dano sofrido)",
			stats = { shielding = 3, critChance = 4, lowHpOffPct = 8, berserkTakenPct = 4 }
		},
		[18] = {
			power = "Égide Planar",
			desc = "+4 Shielding, +10% Resistência a Morte e golpes fortes geram Barreira Dimensional de 7% Max HP (ICD 8s)",
			stats = { shielding = 4, deathResPct = 10 },
			mechanics = {
				{ kind = "barrier", id = "riftsh_18", trigger = "on_hurt", minHitPct = 4, pctMaxHp = 7, durationMs = 4500, icdMs = 8000, effect = CONST_ME_MORTAREA }
			}
		}
	},
	[2522] = { -- Great Shield
		[18] = {
			power = "Colosso Ancestral",
			desc = "+4 Shielding, +260 Max HP, +4% Reflexão e +6% Dano Sagrado em golpes e retaliações",
			stats = { shielding = 4, maxHp = 260, reflectPct = 4, holyPct = 6 }
		}
	},
	[2523] = { -- Blessed Shield
		[15] = {
			power = "Aura Seráfica",
			desc = "+2 Distance, +2 Shielding, +4% Dano Sagrado extra e golpes diretos curam aliado próximo (ICD 4.5s)",
			stats = { distance = 2, shielding = 2, holyProcPct = 4 },
			mechanics = {
				{ kind = "ally_pulse", id = "blessedsh_15", trigger = "hit", radius = 4, healBase = 120, scaleStat = "distance", scaleMult = 1.2, soloFactor = 0.5, icdMs = 4500, effect = CONST_ME_HOLYAREA }
			}
		},
		[18] = {
			power = "Milagre Consagrado",
			desc = "+5 Shielding, +8% Cura e Último Bastião: golpe que leve abaixo de 28% HP mitiga 35%, limpa debuffs e cria Barreira (12% Max HP, ICD 50s)",
			stats = { shielding = 5, healAmpPct = 8 },
			mechanics = {
				{ kind = "last_stand", id = "blessedsh_18", thresholdPct = 28, hitMitigatePct = 35, barrierPct = 12, cleanse = true, icdMs = 50000, effect = CONST_ME_HOLYAREA }
			}
		}
	},

	[2520] = { -- Demon Shield
		[11] = {
			power = "Égide Infernal",
			desc = "+2 ML, +3% Redução de Dano, +7% Resistência a Fogo e bloqueios liberam Contra-Braseiro de Fogo (ICD 2.2s)",
			stats = { ml = 2, reductionPct = 3, fireResPct = 7 },
			mechanics = {
				{ kind = "shield_counter", id = "demonsh_11", dmgType = COMBAT_FIREDAMAGE, baseDmg = 55, scaleStat = "ml", scaleMult = 1.6, icdMs = 2200, effect = CONST_ME_HITBYFIRE }
			}
		},
		[18] = {
			power = "Bastião Demoníaco",
			desc = "+2 Shielding, +4% Redução, +5% Resistência a Fogo e +5% Redução em Box (<=1 SQM)",
			stats = { shielding = 2, reductionPct = 4, fireResPct = 5, boxDefPct = 5 }
		}
	},
	[8902] = { -- Spellbook of Mind Control
		[12] = {
			power = "Domínio Psíquico",
			desc = "+2 ML, +5% Eficiência de Mana Shield, +2% Siphon Mana e ataques restauram 40 Mana com Mana <60% (ICD 2.4s)",
			stats = { ml = 2, manaShieldEffPct = 5, siphonManaPct = 2 },
			mechanics = {
				{ kind = "mana_refund", id = "mindbook_12", trigger = "attack", maxManaBelowPct = 60, refundMana = 40, icdMs = 2400 }
			}
		},
		[13] = {
			power = "Tomo da Simbiose",
			desc = "+2 ML, +6% Cura, +5% dano contra alvos em Lentidão e +8% Potência de DoT",
			stats = { ml = 2, healAmpPct = 6, ccAmpPct = 5, dotAmpPct = 8 }
		}
	},
	[18410] = { -- Prismatic Shield
		[16] = {
			power = "Refração Prismática",
			desc = "+2 Shielding, +4% Redução, +3% Esquiva e esquivar concede Barreira de 6% Max HP (ICD 7s)",
			stats = { shielding = 2, reductionPct = 4, dodgePct = 3 },
			mechanics = {
				{ kind = "barrier", id = "prismsh_16", trigger = "on_dodge", pctMaxHp = 6, durationMs = 4000, icdMs = 7000 }
			}
		},
		[18] = {
			power = "Prisma Sagrado",
			desc = "+3 Shielding, +5% Redução, +4% Reflexão e 3 bloqueios geram Barreira Sagrada de 8% Max HP",
			stats = { shielding = 3, reductionPct = 5, reflectPct = 4 },
			mechanics = {
				{ kind = "charge", id = "prismsh_18", trigger = "hurt", maxStacks = 3, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 5500, climaxType = "barrier", barrierPct = 8, effect = CONST_ME_HOLYDAMAGE }
			}
		}
	},

	-- === ARMAS MELEE ===
	[22403] = { -- Umbral Master Slayer
		[17] = {
			power = "Lâmina da Hemorragia",
			desc = "+3 Sword, 16% Sangramento (90/tick) e atingir alvos sangrando detona Hemorragia (+28% Físico, ICD 1.8s)",
			stats = { sword = 3, bleedChance = 16, bleedDmg = 90 },
			mechanics = {
				{ kind = "cond_exploit", id = "umbral_slayer_17", requires = "bleed", dmgType = COMBAT_PHYSICALDAMAGE, pctOfHit = 0.28, baseBonus = 60, maxDmg = 460, effect = CONST_ME_DRAWBLOOD, icdMs = 1800 }
			}
		}
	},
	[30684] = { -- Blade of Destruction
		[17] = {
			power = "Gume da Carnificina",
			desc = "+2 Sword, +4% Crit Chance e 22% chance de Golpe Eco (40% dano físico após 160ms, ICD 2.4s)",
			stats = { sword = 2, critChance = 4 },
			mechanics = {
				{ kind = "echo_strike", id = "blade_dest_17", chance = 22, pctOfHit = 0.40, dmgType = COMBAT_PHYSICALDAMAGE, delayMs = 160, icdMs = 2400, maxDmg = 480, effect = CONST_ME_HITAREA }
			}
		}
	},
	[30685] = { -- Slayer of Destruction
		[17] = {
			power = "Sentença do Carrasco",
			desc = "+3 Sword, +8% Execução (<=40% HP) e +10% dano enquanto seu HP <=50% (Pacto: +4% dano sofrido)",
			stats = { sword = 3, executePct = 8, lowHpOffPct = 10, berserkTakenPct = 4 }
		}
	},
	[22409] = { -- Umbral Master Chopper
		[17] = {
			power = "Quebra-Placas",
			desc = "+3 Axe, +14% Penetração de Armadura e 24% chance de Clivagem 3x3 em monstros adjacentes (ICD 1.8s)",
			stats = { axe = 3, armorPenPct = 14 },
			mechanics = {
				{ kind = "cleave_splash", id = "umbral_chop_17", chance = 24, radius = 1, maxTargets = 3, pctOfHit = 0.36, maxDmg = 410, dmgType = COMBAT_PHYSICALDAMAGE, icdMs = 1800, effect = CONST_ME_GROUNDSHAKER }
			}
		}
	},
	[30686] = { -- Axe of Destruction
		[17] = {
			power = "Fúria Retalhadora",
			desc = "+2 Axe, +10% Crit Dano e 4 ataques acumulam Explosão Sanguínea 3x3 + 25% chance de drenar 2% Max HP (ICD 2s)",
			stats = { axe = 2, critDamage = 10 },
			mechanics = {
				{ kind = "charge", id = "axe_dest_17", trigger = "hit", maxStacks = 4, stackIcdMs = 750, durationMs = 6000, climaxIcdMs = 4500, climaxType = "area_burst", dmgType = COMBAT_PHYSICALDAMAGE, baseDmg = 120, scaleStat = "melee", scaleMult = 1.6, effect = CONST_ME_DRAWBLOOD },
				{ kind = "vital_leech_proc", id = "axe_dest_leech_17", trigger = "hit", chance = 25, healPctMaxHp = 2, icdMs = 2200, effect = CONST_ME_MAGIC_RED }
			}
		}
	},
	[30687] = { -- Chopper of Destruction
		[17] = {
			power = "Fenda Abissal",
			desc = "+3 Axe, +12% Penetração de Armadura, +8% dano em Box (<=1 SQM) e 14% Sangramento (80/tick)",
			stats = { axe = 3, armorPenPct = 12, closeRangePct = 8, bleedChance = 14, bleedDmg = 80 }
		}
	},
	[22415] = { -- Umbral Master Hammer
		[17] = {
			power = "Esmaga-Crânios",
			desc = "+3 Club, +14% Penetração de Armadura, 18% Concussão (-30% Slow) e +10% dano em alvos lentos",
			stats = { club = 3, armorPenPct = 14, frostSlowChance = 18, frostSlowPct = 30, ccAmpPct = 10 }
		}
	},
	[30688] = { -- Mace of Destruction
		[17] = {
			power = "Martelo Sanguíneo",
			desc = "+2 Club, +3% Life Leech e ataques diretos têm 28% chance de drenar 3% Max HP (ICD 2s)",
			stats = { club = 2, lifeLeech = 3 },
			mechanics = {
				{ kind = "vital_leech_proc", id = "mace_dest_17", trigger = "hit", chance = 28, healPctMaxHp = 3, icdMs = 2000, effect = CONST_ME_MAGIC_RED }
			}
		}
	},
	[30689] = { -- Hammer of Destruction
		[17] = {
			power = "Abalo Sísmico",
			desc = "+3 Club, +15% Penetração de Armadura, 14% Concussão e 22% Onda Sísmica 3x3 em monstros (ICD 1.8s)",
			stats = { club = 3, armorPenPct = 15, frostSlowChance = 14, frostSlowPct = 28 },
			mechanics = {
				{ kind = "cleave_splash", id = "hammer_dest_17", chance = 22, radius = 1, maxTargets = 3, pctOfHit = 0.36, maxDmg = 400, dmgType = COMBAT_PHYSICALDAMAGE, icdMs = 1800, effect = CONST_ME_GROUNDSHAKER }
			}
		}
	},
	[22400] = { -- Umbral Masterblade
		[18] = {
			power = "Lâmina do Juramento",
			desc = "+3 Sword, +2 Shielding e ataques aplicam Marca Sagrada (+8% vuln Physical/Holy por 4s, ICD 3.5s)",
			stats = { sword = 3, shielding = 2 },
			mechanics = {
				{ kind = "elemental_mark", id = "umbral_blade_18", markKind = "holy", bonusPct = 8, durationSec = 4, icdMs = 3500, effect = CONST_ME_HOLYDAMAGE }
			}
		}
	},
	[22406] = { -- Umbral Master Axe
		[18] = {
			power = "Machado do Vigia",
			desc = "+3 Axe, +2 Shielding e golpes diretos concedem Barreira Sagrada de 7% Max HP por 4.5s (ICD 8s)",
			stats = { axe = 3, shielding = 2 },
			mechanics = {
				{ kind = "barrier", id = "umbral_axe_18", trigger = "on_attack", pctMaxHp = 7, durationMs = 4500, icdMs = 8000, effect = CONST_ME_HOLYDAMAGE }
			}
		}
	},
	[22412] = { -- Umbral Master Mace
		[18] = {
			power = "Veredito Sagrado",
			desc = "+3 Club, +8% Dano Sagrado e converte +14% do dano físico básico em dano secundário Holy",
			stats = { club = 3, holyPct = 8 },
			mechanics = {
				{ kind = "hybrid_split", id = "umbral_mace_18", fromType = COMBAT_PHYSICALDAMAGE, toType = COMBAT_HOLYDAMAGE, pct = 0.14, maxDmg = 260 }
			}
		}
	},
	[32423] = { -- Falcon Longsword
		[17] = {
			power = "Talho da Águia",
			desc = "+3 Sword, 16% Sangramento (95/tick) e abates recuperam 260 HP e concedem +20 Speed por 3s (ICD 1.5s)",
			stats = { sword = 3, bleedChance = 16, bleedDmg = 95, killHealHp = 260, killHasteSpeed = 20 }
		},
		[18] = {
			power = "Espada da Cruzada",
			desc = "+3 Sword, +3 Shielding, +5% Redução em Box e 4 ataques liberam Pulso Curativo no aliado próximo",
			stats = { sword = 3, shielding = 3, boxDefPct = 5 },
			mechanics = {
				{ kind = "charge", id = "flongsword_18", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 5000, climaxType = "heal_pulse", baseDmg = 130, scaleStat = "shielding", scaleMult = 1.8, effect = CONST_ME_HOLYAREA }
			}
		}
	},
	[32424] = { -- Falcon Battleaxe
		[17] = {
			power = "Alabarda Tempestuosa",
			desc = "+3 Axe, +8% Energia, 14% Cadeia Elétrica (+85) e 20% chance de Eco Voltaico (40% dano em Energy)",
			stats = { axe = 3, energyPct = 8, chainShockChance = 14, chainShockDmg = 85 },
			mechanics = {
				{ kind = "echo_strike", id = "fbattleaxe_17", chance = 20, pctOfHit = 0.40, dmgType = COMBAT_ENERGYDAMAGE, delayMs = 160, icdMs = 2400, maxDmg = 460, effect = CONST_ME_ENERGYHIT }
			}
		},
		[18] = {
			power = "Alabarda do Relâmpago",
			desc = "+3 Axe, +3 Shielding, +7% Energia, +4% Redução em Box e 14% Descarga em Cadeia (+80)",
			stats = { axe = 3, shielding = 3, energyPct = 7, boxDefPct = 4, chainShockChance = 14, chainShockDmg = 80 }
		}
	},
	[32425] = { -- Falcon Mace
		[17] = {
			power = "Impacto Voltaico",
			desc = "+2 Club, +10% Penetração de Armadura e atingir alvos lentos detona Sobrecarga (+26% Energy, ICD 1.8s)",
			stats = { club = 2, armorPenPct = 10 },
			mechanics = {
				{ kind = "cond_exploit", id = "fmace_17", requires = "slow", dmgType = COMBAT_ENERGYDAMAGE, pctOfHit = 0.26, baseBonus = 60, maxDmg = 430, effect = CONST_ME_ENERGYHIT, icdMs = 1800 }
			}
		},
		[18] = {
			power = "Maça do Templário",
			desc = "+3 Club, +3% Redução de Dano e 3 ataques em combate acumulam Barreira de Égide (8% Max HP)",
			stats = { club = 3, reductionPct = 3 },
			mechanics = {
				{ kind = "charge", id = "fmace_18", trigger = "hit", maxStacks = 3, stackIcdMs = 800, durationMs = 6000, climaxIcdMs = 5500, climaxType = "barrier", barrierPct = 8, effect = CONST_ME_HOLYDAMAGE }
			}
		}
	},
	[30886] = { -- Gnome Sword
		[17] = {
			power = "Gume Voltaico",
			desc = "+2 Sword, +3% Crit Chance e 22% chance de Eco Elétrico (38% dano em Energy após 160ms, ICD 2.3s)",
			stats = { sword = 2, critChance = 3 },
			mechanics = {
				{ kind = "echo_strike", id = "gnomesw_17", chance = 22, pctOfHit = 0.38, dmgType = COMBAT_ENERGYDAMAGE, delayMs = 160, icdMs = 2300, maxDmg = 450, effect = CONST_ME_ENERGYHIT }
			}
		},
		[18] = {
			power = "Lâmina Tesla",
			desc = "+2 Sword, +2 Shielding, +7% Energia, +6% Resistência a Energia e 14% Descarga em Cadeia (+75)",
			stats = { sword = 2, shielding = 2, energyPct = 7, energyResPct = 6, chainShockChance = 14, chainShockDmg = 75 }
		}
	},
	[25416] = { -- Impaler of the Igniter
		[17] = {
			power = "Estocada Cauterizante",
			desc = "+3 Sword, 16% Queimadura (75/tick) e atingir alvos queimando explode em Chamas 3x3 (+26% Fire, ICD 1.8s)",
			stats = { sword = 3, burnChance = 16, burnDmg = 75 },
			mechanics = {
				{ kind = "cond_exploit", id = "impaler_17", requires = "fire", dmgType = COMBAT_FIREDAMAGE, pctOfHit = 0.26, baseBonus = 55, maxDmg = 420, splashRadius = 1, effect = CONST_ME_FIREAREA, icdMs = 1800 }
			}
		},
		[18] = {
			power = "Lança Purificadora",
			desc = "+2 Sword, +6% Fogo, +7% dano vs alvos com DoT e 14% Queimadura (65/tick)",
			stats = { sword = 2, firePct = 6, dotAmpPct = 7, burnChance = 14, burnDmg = 65 }
		}
	},
	[7431] = { -- Demonbone
		[18] = {
			power = "Osso Profano",
			desc = "+3 Club, +10% Penetração de Armadura e ao atacar/bloquear abaixo de 55% HP drena 3% Max HP (ICD 2.2s)",
			stats = { club = 3, armorPenPct = 10 },
			mechanics = {
				{ kind = "vital_leech_proc", id = "demonbone_18_a", trigger = "hit", chance = 30, hpBelowPct = 55, healPctMaxHp = 3, icdMs = 2200, effect = CONST_ME_MAGIC_RED },
				{ kind = "vital_leech_proc", id = "demonbone_18_h", trigger = "hurt", chance = 30, hpBelowPct = 55, healPctMaxHp = 3, icdMs = 2400, effect = CONST_ME_MAGIC_RED }
			}
		},
		[17] = {
			power = "Porrete Demoníaco",
			desc = "+3 Club, +4% Life Leech e +9% dano enquanto seu HP <=50%",
			stats = { club = 3, lifeLeech = 4, lowHpOffPct = 9 }
		}
	},
	[25383] = { -- Rift Lance
		[17] = {
			power = "Lança da Ruptura",
			desc = "+3 Axe, 16% Sangramento (85/tick) e golpes em alvos sangrando disparam Eco Perfurante (+36% Físico, ICD 2s)",
			stats = { axe = 3, bleedChance = 16, bleedDmg = 85 },
			mechanics = {
				{ kind = "cond_exploit", id = "riftlance_17", requires = "bleed", dmgType = COMBAT_PHYSICALDAMAGE, pctOfHit = 0.30, baseBonus = 60, maxDmg = 440, effect = CONST_ME_DRAWBLOOD, icdMs = 2000 }
			}
		}
	},

	[2400] = { -- Magic Sword
		[17] = {
			power = "Lâmina da Bravura",
			desc = "+3 Sword, +4% Físico, 14% Sangramento (65/tick) e +4% Execução (HP <=30%)",
			stats = { sword = 3, physicalPct = 4, bleedChance = 14, bleedDmg = 65, executePct = 4 }
		},
		[18] = {
			power = "Fio do Valor",
			desc = "+2 Sword, +2 Shielding, +4% Redução e 4 golpes carregam Barreira Sagrada de 8% Max HP",
			stats = { sword = 2, shielding = 2, reductionPct = 4 },
			mechanics = {
				{ kind = "charge", id = "magicsword_18", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 5500, climaxType = "barrier", barrierPct = 8, effect = CONST_ME_HOLYDAMAGE }
			}
		}
	},
	[8924] = { -- Hellforged Axe
		[17] = {
			power = "Forja do Abismo",
			desc = "+3 Axe, +5% Fogo, 14% Queimadura (70/tick) e golpes em alvos queimando detonam Brasa Adicional (ICD 2s)",
			stats = { axe = 3, firePct = 5, burnChance = 14, burnDmg = 70 },
			mechanics = {
				{ kind = "cond_exploit", id = "hellforged_17", requires = "fire", dmgType = COMBAT_FIREDAMAGE, pctOfHit = 0.24, baseBonus = 50, maxDmg = 410, effect = CONST_ME_HITBYFIRE, icdMs = 2000 }
			}
		}
	},
	[8925] = { -- Solar Axe
		[18] = {
			power = "Chama Solar",
			desc = "+3 Axe, +14% do golpe físico convertido em Sagrado e +6% Cura recebida",
			stats = { axe = 3, healAmpPct = 6 },
			mechanics = {
				{ kind = "hybrid_split", id = "solaraxe_18", fromType = COMBAT_PHYSICALDAMAGE, toType = COMBAT_HOLYDAMAGE, pct = 0.14, maxDmg = 260 }
			}
		}
	},
	[15414] = { -- Ornate Mace
		[18] = {
			power = "Maça Consagrada",
			desc = "+3 Club, +20% Cura de Poções, +120 HP extra ao usar poções (ICD 8s) e +4% Redução em Box",
			stats = { club = 3, potionAmpPct = 20, potionExtraHp = 120, boxDefPct = 4 }
		}
	},

	-- === ARCOS & MUNICOES ===
	[22418] = { -- Umbral Master Bow
		[15] = {
			power = "Saraivada Solar",
			desc = "+3 Distance, +5% Dano Sagrado extra e 4 disparos acumulam Explosão Solar 3x3 em Holy",
			stats = { distance = 3, holyProcPct = 5 },
			mechanics = {
				{ kind = "charge", id = "umbral_bow_15", trigger = "hit", maxStacks = 4, stackIcdMs = 750, durationMs = 6000, climaxIcdMs = 4500, climaxType = "area_burst", dmgType = COMBAT_HOLYDAMAGE, baseDmg = 125, scaleStat = "distance", scaleMult = 1.6, effect = CONST_ME_HOLYAREA }
			}
		}
	},
	[22421] = { -- Umbral Master Crossbow
		[15] = {
			power = "Balestra do Julgamento",
			desc = "+3 Distance, +12% Penetração de Armadura, +8% Crit Dano e +9% dano à distância (>=4 SQMs)",
			stats = { distance = 3, armorPenPct = 12, critDamage = 8, sniperPct = 9 }
		}
	},
	[8854] = { -- Warsinger Bow
		[15] = {
			power = "Cântico da Precisão",
			desc = "+3 Distance, +5% Dano Sagrado e 22% chance de Disparo Eco Sagrado (42% dano em Holy, ICD 2.3s)",
			stats = { distance = 3, holyPct = 5 },
			mechanics = {
				{ kind = "echo_strike", id = "warsinger_15", chance = 22, pctOfHit = 0.42, dmgType = COMBAT_HOLYDAMAGE, delayMs = 160, icdMs = 2300, maxDmg = 470, effect = CONST_ME_HOLYDAMAGE, distEffect = CONST_ANI_HOLY }
			}
		}
	},
	[30690] = { -- Bow of Destruction
		[16] = {
			power = "Arco do Bastião",
			desc = "+2 Distance, +4% Redução em Box (<=1 SQM) e 3 disparos seguidos geram Barreira Protetora de 8% Max HP",
			stats = { distance = 2, boxDefPct = 4 },
			mechanics = {
				{ kind = "charge", id = "bow_dest_16", trigger = "hit", maxStacks = 3, stackIcdMs = 800, durationMs = 6000, climaxIcdMs = 5500, climaxType = "barrier", barrierPct = 8, effect = CONST_ME_HOLYDAMAGE }
			}
		}
	},
	[30691] = { -- Crossbow of Destruction
		[16] = {
			power = "Disparo Quebra-Linha",
			desc = "+2 Distance, +14% Penetração de Armadura, +8% dano à queima-roupa (<=1 SQM) e +5% Execução",
			stats = { distance = 2, armorPenPct = 14, closeRangePct = 8, executePct = 5 }
		}
	},
	[32418] = { -- Falcon Bow
		[15] = {
			power = "Olho Celestial",
			desc = "+3 Distance, +10% Penetração de Armadura e 22% chance de Ricochete Sagrado em até 2 monstros (ICD 1.7s)",
			stats = { distance = 3, armorPenPct = 10 },
			mechanics = {
				{ kind = "ricochet", id = "fbow_15", chance = 22, radius = 2, maxTargets = 2, pctOfHit = 0.40, maxDmg = 370, dmgType = COMBAT_HOLYDAMAGE, icdMs = 1700, effect = CONST_ME_HOLYDAMAGE, distEffect = CONST_ANI_FLASHARROW }
			}
		},
		[16] = {
			power = "Arco da Cidadela",
			desc = "+3 Distance, +3% Redução de Dano, Marca Sagrada (+8% vuln) e 25% chance de curar 2% Max HP ao acertar",
			stats = { distance = 3, reductionPct = 3 },
			mechanics = {
				{ kind = "elemental_mark", id = "fbow_16", markKind = "holy", bonusPct = 8, durationSec = 4, icdMs = 3500, effect = CONST_ME_HOLYDAMAGE },
				{ kind = "vital_leech_proc", id = "fbow_leech_16", trigger = "hit", chance = 25, healPctMaxHp = 2, icdMs = 2200, effect = CONST_ME_MAGIC_GREEN }
			}
		}
	},
	[25522] = { -- Rift Bow
		[15] = {
			power = "Flecha da Fenda",
			desc = "+3 Distance, +3% Crit Chance e 22% chance de Ricochete Voltaico em até 2 monstros próximos (ICD 1.7s)",
			stats = { distance = 3, critChance = 3 },
			mechanics = {
				{ kind = "ricochet", id = "riftbow_15", chance = 22, radius = 2, maxTargets = 2, pctOfHit = 0.40, maxDmg = 360, dmgType = COMBAT_ENERGYDAMAGE, icdMs = 1700, effect = CONST_ME_ENERGYHIT, distEffect = CONST_ANI_ENERGY }
			}
		}
	},
	[25523] = { -- Rift Crossbow
		[16] = {
			power = "Balestra Dimensional",
			desc = "+3 Distance, +12% Penetração de Armadura, +4% Redução de Dano e 14% Lentidão nos alvos",
			stats = { distance = 3, armorPenPct = 12, reductionPct = 4, frostSlowChance = 14, frostSlowPct = 26 }
		}
	},
	[16111] = { -- Thorn Spitter
		[15] = {
			power = "Virote Farpado",
			desc = "+3 Distance, 16% Sangramento (75/tick) e atingir alvos sangrando detona Ruptura (+25% Físico, ICD 1.8s)",
			stats = { distance = 3, bleedChance = 16, bleedDmg = 75 },
			mechanics = {
				{ kind = "cond_exploit", id = "thorn_15", requires = "bleed", dmgType = COMBAT_PHYSICALDAMAGE, pctOfHit = 0.25, baseBonus = 50, maxDmg = 390, effect = CONST_ME_DRAWBLOOD, icdMs = 1800 }
			}
		},
		[16] = {
			power = "Espinhos da Muralha",
			desc = "+2 Distance, +8% dano contra alvos com DoT e 14% Sangramento (70/tick)",
			stats = { distance = 2, dotAmpPct = 8, bleedChance = 14, bleedDmg = 70 }
		}
	},
	[29058] = { -- Spectral Bolt
		[15] = {
			power = "Virote Espectral",
			desc = "+10% Penetração de Armadura, +6% Crit Dano e +8% dano à distância (>=4 SQMs)",
			stats = { armorPenPct = 10, critDamage = 6, sniperPct = 8 }
		}
	},
	[18304] = { -- Crystalline Arrow
		[15] = {
			power = "Estilhaço Prismático",
			desc = "+8% Penetração de Armadura e 22% chance de Ricochete Cristalino em 1 monstro próximo (ICD 1.6s)",
			stats = { armorPenPct = 8 },
			mechanics = {
				{ kind = "ricochet", id = "crystarrow_15", chance = 22, radius = 2, maxTargets = 1, pctOfHit = 0.38, maxDmg = 330, dmgType = COMBAT_PHYSICALDAMAGE, icdMs = 1600, effect = CONST_ME_HITAREA, distEffect = CONST_ANI_CRYSTALLINEARROW }
			}
		}
	},
	[29057] = { -- Diamond Arrow
		[16] = {
			power = "Chuva de Diamante",
			desc = "+8% Penetração de Armadura, +5% dano em Box (<=1 SQM) e 12% Sangramento (60/tick)",
			stats = { armorPenPct = 8, closeRangePct = 5, bleedChance = 12, bleedDmg = 60 }
		},
		[15] = {
			power = "Tempestade Diamante",
			desc = "+4% Dano Sagrado extra em disparos e +5% dano contra alvos afetados por DoT",
			stats = { holyProcPct = 4, dotAmpPct = 5 }
		}
	},

	[8851] = { -- Royal Crossbow
		[16] = {
			power = "Virote Real",
			desc = "+2 Distance, +10% Penetração de Armadura, +4% Físico e +6% Defesa HP Baixo",
			stats = { distance = 2, armorPenPct = 10, physicalPct = 4, lowHpDefPct = 6 }
		}
	},
	[8852] = { -- The Devileye
		[15] = {
			power = "Olho Purificado",
			desc = "+3% Crit Chance, +14% Crit Damage e +6% dano à distância (>=4 SQMs) por +4% dano sofrido",
			stats = { critChance = 3, critDamage = 14, sniperPct = 6, berserkTakenPct = 4 }
		},
		[16] = {
			power = "Mira Implacável",
			desc = "+3 Distance, +12% Penetração de Armadura e 20% de Eco Físico retardado (ICD 2.4s)",
			stats = { distance = 3, armorPenPct = 12 },
			mechanics = {
				{ kind = "echo_strike", id = "devileye_16", chance = 20, pctOfHit = 0.36, dmgType = COMBAT_PHYSICALDAMAGE, delayMs = 150, icdMs = 2400, maxDmg = 430, effect = CONST_ME_HITAREA }
			}
		}
	},
	[15643] = { -- Hive Bow
		[15] = {
			power = "Enxame Áureo",
			desc = "+2 Distance, +5% Sagrado, 18% Ricochete Sagrado (ICD 1.8s) e 4 disparos geram Pulso Áureo no grupo",
			stats = { distance = 2, holyPct = 5 },
			mechanics = {
				{ kind = "ricochet", id = "hivebow_15", chance = 18, radius = 2, maxTargets = 2, pctOfHit = 0.36, maxDmg = 340, dmgType = COMBAT_HOLYDAMAGE, icdMs = 1800, effect = CONST_ME_HOLYDAMAGE, distEffect = CONST_ANI_FLASHARROW },
				{ kind = "charge", id = "hivebow_chg_15", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 5500, climaxType = "heal_pulse", baseDmg = 115, scaleStat = "distance", scaleMult = 1.3, effect = CONST_ME_HOLYAREA }
			}
		}
	},
	[6529] = { -- Infernal Bolt
		[15] = {
			power = "Fagulha Consagrada",
			desc = "+5% Proc Sagrado, +4% Fogo e 12% Queimadura (60/tick) nos disparos",
			stats = { holyProcPct = 5, firePct = 4, burnChance = 12, burnDmg = 60 }
		},
		[16] = {
			power = "Ponta Perfurante",
			desc = "+10% Penetração de Armadura, +4% Execução (HP <=30%) e +60 HP ao abater inimigos (ICD 1.2s)",
			stats = { armorPenPct = 10, executePct = 4, killHealHp = 60 }
		}
	},

	-- === ELMOS ===
	[9778] = { -- Yalahari Mask
		[11] = {
			power = "Mente Incandescente",
			desc = "+1 ML, +5% Fogo e ataques/feitiços reembolsam 40 Mana (ICD 2.2s)",
			stats = { ml = 1, firePct = 5 },
			mechanics = {
				{ kind = "mana_refund", id = "ymask_11", trigger = "attack", refundMana = 40, icdMs = 2200 }
			}
		},
		[12] = {
			power = "Mente Abissal",
			desc = "+1 ML, +7% Eficiência de Mana Shield e +8% dano quando Mana >=70%",
			stats = { ml = 1, manaShieldEffPct = 7, highManaDmgPct = 8 }
		}
	},
	[12645] = { -- Elite Draken Helmet
		[15] = {
			power = "Olho do Dragão",
			desc = "+2 Distance, +3% Crit Chance e +6% dano à distância (>=4 SQMs)",
			stats = { distance = 2, critChance = 3, sniperPct = 6 }
		}
	},
	[18403] = { -- Prismatic Helmet
		[16] = {
			power = "Elmo da Guarda",
			desc = "+3% Redução de Dano, +7% Defesa HP Baixo (<=45%) e +5% Redução em Box (<=1 SQM)",
			stats = { reductionPct = 3, lowHpDefPct = 7, boxDefPct = 5 }
		}
	},
	[2493] = { -- Demon Helmet
		[17] = {
			power = "Fúria Demoníaca",
			desc = "+2 Melee, +5% Execução e +8% dano quando seu HP <=50% (Pacto: +4% dano sofrido)",
			stats = { melee = 2, executePct = 5, lowHpOffPct = 8, berserkTakenPct = 4 }
		}
	},
	[11302] = { -- Zaoan Helmet
		[18] = {
			power = "Capacete Imperial",
			desc = "+2 Shielding, +3% Redução de Dano e 30% chance ao ser atingido de recuperar 2% Max HP e 2% Mana (ICD 2.5s)",
			stats = { shielding = 2, reductionPct = 3 },
			mechanics = {
				{ kind = "vital_leech_proc", id = "zaoan_18", trigger = "hurt", chance = 30, healPctMaxHp = 2, manaPctMaxMana = 2, icdMs = 2500 }
			}
		}
	},
	[32414] = { -- Falcon Circlet
		[11] = {
			power = "Coroa da Chama",
			desc = "+2 ML, +4% Fogo e ataques aplicam Marca Solar (+8% vuln Fire por 4s, ICD 3.5s)",
			stats = { ml = 2, firePct = 4 },
			mechanics = {
				{ kind = "elemental_mark", id = "fcirclet_11", markKind = "fire", bonusPct = 8, durationSec = 4, icdMs = 3500, effect = CONST_ME_HITBYFIRE }
			}
		},
		[12] = {
			power = "Diadema do Vazio",
			desc = "+2 ML, +5% Morte e impactos sob Utamo Vita geram Barreira Etérea de 6% Max HP (ICD 3s)",
			stats = { ml = 2, deathPct = 5 },
			mechanics = {
				{ kind = "mana_shield_absorb", id = "fcirclet_12", convertBarrierPct = 6, icdMs = 3000, effect = CONST_ME_MORTAREA }
			}
		}
	},
	[32415] = { -- Falcon Coif
		[15] = {
			power = "Visor Celestial",
			desc = "+2 Distance, +4% Crit Chance e disparos ativam Pulso Sagrado curando aliado próximo (ICD 4.5s)",
			stats = { distance = 2, critChance = 4 },
			mechanics = {
				{ kind = "ally_pulse", id = "fcoif_15", trigger = "hit", radius = 4, healBase = 115, scaleStat = "distance", scaleMult = 1.2, soloFactor = 0.5, icdMs = 4500, effect = CONST_ME_HOLYAREA }
			}
		},
		[16] = {
			power = "Elmo Sentinela",
			desc = "+2 Distance, +2 Shielding, +3% Redução de Dano e +6% Redução em Box (<=1 SQM)",
			stats = { distance = 2, shielding = 2, reductionPct = 3, boxDefPct = 6 }
		}
	},
	[30882] = { -- Gnome Helmet
		[13] = {
			power = "Elmo Telúrico",
			desc = "+2 ML, +5% Terra e +8% dano contra alvos afetados por DoT",
			stats = { ml = 2, earthPct = 5, dotAmpPct = 8 }
		},
		[15] = {
			power = "Visor Voltaico",
			desc = "+2 Distance, +4% Energia e 12% Descarga Elétrica em Cadeia (+70)",
			stats = { distance = 2, energyPct = 4, chainShockChance = 12, chainShockDmg = 70 }
		},
		[12] = {
			power = "Coroa Entrópica",
			desc = "+2 ML, +5% Energia, +6% Resistência a Energia e 10% Descarga em Cadeia (+65)",
			stats = { ml = 2, energyPct = 5, energyResPct = 6, chainShockChance = 10, chainShockDmg = 65 }
		}
	},
	[5903] = { -- Ferumbras' Hat
		[11] = {
			power = "Coroa do Arquimago",
			desc = "+3 ML, +10% Crit Dano e +10% dano com Mana >=70% (Pacto: +4% dano sofrido)",
			stats = { ml = 3, critDamage = 10, highManaDmgPct = 10, berserkTakenPct = 4 }
		},
		[12] = {
			power = "Soberania do Vazio",
			desc = "+3 ML, +10% Eficiência de Mana Shield e feitiços reembolsam 60 Mana (ICD 2s)",
			stats = { ml = 3, manaShieldEffPct = 10 },
			mechanics = {
				{ kind = "mana_refund", id = "feruhat_12", trigger = "attack", refundMana = 60, icdMs = 2000, effect = CONST_ME_MAGIC_BLUE }
			}
		}
	},
	[27756] = { -- Porcelain Mask
		[13] = {
			power = "Máscara de Jade",
			desc = "+2 ML, +8% Cura e magias de cura disparam Pulso Vital no aliado mais ferido (ICD 4s)",
			stats = { ml = 2, healAmpPct = 8 },
			mechanics = {
				{ kind = "ally_pulse", id = "porcelain_13", trigger = "heal", radius = 4, healBase = 130, scaleStat = "ml", scaleMult = 1.5, soloFactor = 0.5, icdMs = 4000, effect = CONST_ME_MAGIC_GREEN }
			}
		},
		[14] = {
			power = "Porcelana Gélida",
			desc = "+2 ML, +5% Gelo e +8% dano contra alvos sob lentidão/paralisia",
			stats = { ml = 2, icePct = 5, ccAmpPct = 8 }
		}
	},
	[25410] = { -- Visage of the End Days
		[17] = {
			power = "Semblante do Carrasco",
			desc = "+2 Melee, +10% Crit Dano e abater criaturas restaura 250 HP e 100 Mana (ICD 1.5s)",
			stats = { melee = 2, critDamage = 10, killHealHp = 250, killHealMana = 100 }
		},
		[18] = {
			power = "Semblante da Fortaleza",
			desc = "+3 Shielding, +10% Defesa HP Baixo e bloqueios melee ativam Contra-Golpe Físico (ICD 2.2s)",
			stats = { shielding = 3, lowHpDefPct = 10 },
			mechanics = {
				{ kind = "shield_counter", id = "visage_18", dmgType = COMBAT_PHYSICALDAMAGE, baseDmg = 60, scaleMult = 2.2, icdMs = 2200, effect = CONST_ME_HITAREA }
			}
		}
	},

	[2498] = { -- Royal Helmet
		[15] = {
			power = "Elmo da Coroa",
			desc = "+2 Distance, +5% Sagrado e +6% dano enquanto Mana >=70%",
			stats = { distance = 2, holyPct = 5, highManaDmgPct = 6 }
		},
		[18] = {
			power = "Comandante Real",
			desc = "+150 Max HP, +3% Redução, +5% Cura e +6% Defesa em Box (<=1 SQM)",
			stats = { maxHp = 150, reductionPct = 3, healAmpPct = 5, boxDefPct = 6 }
		}
	},
	[15408] = { -- Depth Galea
		[14] = {
			power = "Elmo Abissal",
			desc = "+1 ML, +18 Mana/s, +6% Gelo e +5% dano em alvos sob Lentidão",
			stats = { ml = 1, manaRegen = 18, icePct = 6, ccAmpPct = 5 }
		},
		[16] = {
			power = "Escafandro Blindado",
			desc = "+150 Max HP, +4% Redução, +7% Resistência a Gelo e +6% Defesa HP Baixo",
			stats = { maxHp = 150, reductionPct = 4, iceResPct = 7, lowHpDefPct = 6 }
		}
	},

	-- === ARMADURAS ===
	[12643] = { -- Royal Scale Robe
		[11] = {
			power = "Manto das Brasas",
			desc = "+2 ML, +5% Fogo, +5% Resistência a Fogo e 12% Queimadura (65/tick)",
			stats = { ml = 2, firePct = 5, fireResPct = 5, burnChance = 12, burnDmg = 65 }
		},
		[14] = {
			power = "Escamas Gélidas",
			desc = "+2 ML, +5% Gelo e 22% chance de Eco Glacial (35% dano em Ice após 160ms, ICD 2.4s)",
			stats = { ml = 2, icePct = 5 },
			mechanics = {
				{ kind = "echo_strike", id = "rscale_14", chance = 22, pctOfHit = 0.35, dmgType = COMBAT_ICEDAMAGE, delayMs = 160, icdMs = 2400, maxDmg = 430, effect = CONST_ME_ICEATTACK }
			}
		}
	},
	[9776] = { -- Yalahari Armor
		[12] = {
			power = "Couraça do Vazio",
			desc = "+5% Morte, +8% Eficiência de Mana Shield e golpes fortes geram Barreira de 7% Max HP (ICD 8s)",
			stats = { deathPct = 5, manaShieldEffPct = 8 },
			mechanics = {
				{ kind = "barrier", id = "yarmor_12", trigger = "on_hurt", minHitPct = 4, pctMaxHp = 7, durationMs = 4500, icdMs = 8000, effect = CONST_ME_MORTAREA }
			}
		}
	},
	[18399] = { -- Gill Coat
		[13] = {
			power = "Manto das Brânquias",
			desc = "+2 ML, +5% Terra, +6% Cura e +7% dano contra alvos com DoT",
			stats = { ml = 2, earthPct = 5, healAmpPct = 6, dotAmpPct = 7 }
		}
	},
	[8888] = { -- Master Archer's Armor
		[15] = {
			power = "Couraça da Luz",
			desc = "+2 Distance, +4% Dano Sagrado extra e +6% dano à distância (>=4 SQMs)",
			stats = { distance = 2, holyProcPct = 4, sniperPct = 6 }
		},
		[16] = {
			power = "Couraça do Arqueiro Real",
			desc = "+2 Distance, +160 Max HP, +4% Esquiva e esquivar dispara Contra-Flecha Holy (ICD 2s)",
			stats = { distance = 2, maxHp = 160, dodgePct = 4 },
			mechanics = {
				{ kind = "dodge_react", id = "maa_16", counterDmg = 85, scaleStat = "distance", scaleMult = 1.0, dmgType = COMBAT_HOLYDAMAGE, icdMs = 2000, effect = CONST_ME_HOLYDAMAGE, distEffect = CONST_ANI_HOLY }
			}
		}
	},
	[15407] = { -- Depth Lorica
		[16] = {
			power = "Escama Abissal",
			desc = "+2 Distance, +3% Redução de Dano, +180 Max HP e +7% Resistência a Morte",
			stats = { distance = 2, reductionPct = 3, maxHp = 180, deathResPct = 7 }
		}
	},
	[12642] = { -- Royal Draken Mail
		[17] = {
			power = "Escama do Dragão",
			desc = "+2 Melee, +220 Max HP, +3% Life Leech e +5% dano corpo a corpo (<=1 SQM)",
			stats = { melee = 2, maxHp = 220, lifeLeech = 3, closeRangePct = 5 }
		}
	},
	[15406] = { -- Ornate Chestplate
		[18] = {
			power = "Peitoral Inabalável",
			desc = "+300 Max HP, +4% Redução e Último Bastião: abaixo de 26% HP mitiga 35% + Barreira 12% Max HP (ICD 50s)",
			stats = { maxHp = 300, reductionPct = 4 },
			mechanics = {
				{ kind = "last_stand", id = "ornate_chest_18", thresholdPct = 26, hitMitigatePct = 35, barrierPct = 12, cleanse = false, icdMs = 50000, effect = CONST_ME_HOLYAREA }
			}
		}
	},
	[32419] = { -- Falcon Plate
		[17] = {
			power = "Placa Carmesim",
			desc = "+2 Melee, +280 Max HP e golpes fortes (>=4% HP) ativam Barreira Sanguínea de 8% Max HP (ICD 8s)",
			stats = { melee = 2, maxHp = 280 },
			mechanics = {
				{ kind = "barrier", id = "fplate_17", trigger = "on_hurt", minHitPct = 4, pctMaxHp = 8, durationMs = 4500, icdMs = 8000, effect = CONST_ME_DRAWBLOOD }
			}
		},
		[18] = {
			power = "Placa Soberana",
			desc = "+320 Max HP, +5% Redução de Dano, +4% Reflexão e +5% Redução em Box (<=1 SQM)",
			stats = { maxHp = 320, reductionPct = 5, reflectPct = 4, boxDefPct = 5 }
		}
	},
	[30883] = { -- Gnome Armor
		[15] = {
			power = "Cota Faraday",
			desc = "+2 Distance, +4% Esquiva e ao esquivar ganha +28 Velocidade por 2.5s e +3% Max Mana (ICD 2s)",
			stats = { distance = 2, dodgePct = 4 },
			mechanics = {
				{ kind = "dodge_react", id = "gnomearm_15", hasteSpeed = 28, hasteMs = 2500, manaGainPct = 3, icdMs = 2000 }
			}
		},
		[16] = {
			power = "Núcleo Prismático",
			desc = "+240 Max HP, +4% Redução e bloqueios corpo a corpo disparam Contra-Choque Elétrico (ICD 2.2s)",
			stats = { maxHp = 240, reductionPct = 4 },
			mechanics = {
				{ kind = "shield_counter", id = "gnomearm_16", dmgType = COMBAT_ENERGYDAMAGE, baseDmg = 60, scaleMult = 2.1, icdMs = 2200, effect = CONST_ME_ENERGYHIT }
			}
		}
	},
	[25190] = { -- Firemind Raiment
		[11] = {
			power = "Núcleo Magmático",
			desc = "+2 ML, +6% Fogo e atingir alvos queimando gera Combustão (+24% Fire extra, ICD 1.8s)",
			stats = { ml = 2, firePct = 6 },
			mechanics = {
				{ kind = "cond_exploit", id = "firemind_11", requires = "fire", dmgType = COMBAT_FIREDAMAGE, pctOfHit = 0.24, baseBonus = 50, maxDmg = 410, effect = CONST_ME_FIREAREA, icdMs = 1800 }
			}
		}
	},
	[25191] = { -- Earthmind Raiment
		[13] = {
			power = "Manto Terramântico",
			desc = "+2 ML, +6% Terra e 4 ataques em combate liberam Pulso Silvestre curando aliado próximo",
			stats = { ml = 2, earthPct = 6 },
			mechanics = {
				{ kind = "charge", id = "earthmind_13", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 5000, climaxType = "heal_pulse", baseDmg = 135, scaleStat = "ml", scaleMult = 1.5, effect = CONST_ME_MAGIC_GREEN }
			}
		}
	},
	[25192] = { -- Thundermind Raiment
		[12] = {
			power = "Manto da Tormenta",
			desc = "+2 ML, +6% Energia, 10% Cadeia Elétrica (+60) e 20% chance de Eco Voltaico (38% Energy)",
			stats = { ml = 2, energyPct = 6, chainShockChance = 10, chainShockDmg = 60 },
			mechanics = {
				{ kind = "echo_strike", id = "thundermind_12", chance = 20, pctOfHit = 0.38, dmgType = COMBAT_ENERGYDAMAGE, delayMs = 160, icdMs = 2400, maxDmg = 440, effect = CONST_ME_ENERGYHIT }
			}
		}
	},
	[25193] = { -- Frostmind Raiment
		[14] = {
			power = "Manto Permafrost",
			desc = "+2 ML, +6% Gelo, 14% Lentidão Gélida (-30%) e +10% dano contra alvos lentos",
			stats = { ml = 2, icePct = 6, frostSlowChance = 14, frostSlowPct = 30, ccAmpPct = 10 }
		}
	},
	[25186] = { -- Firesoul Tabard
		[15] = {
			power = "Tabardo Ígneo",
			desc = "+2 Distance, +5% Fogo, 12% Queimadura (60/tick) e +14% do dano físico convertido em Fogo extra",
			stats = { distance = 2, firePct = 5, burnChance = 12, burnDmg = 60 },
			mechanics = {
				{ kind = "hybrid_split", id = "firesoul_15", fromType = COMBAT_PHYSICALDAMAGE, toType = COMBAT_FIREDAMAGE, pct = 0.14, maxDmg = 250 }
			}
		}
	},
	[25187] = { -- Earthsoul Tabard
		[16] = {
			power = "Tabardo do Bastião",
			desc = "+2 Distance, +3% Redução de Dano, +8% Defesa HP Baixo e +7% Resistência a Terra",
			stats = { distance = 2, reductionPct = 3, lowHpDefPct = 8, earthResPct = 7 }
		}
	},
	[25174] = { -- Fireheart Cuirass
		[17] = {
			power = "Couraça Fornalha",
			desc = "+2 Melee, +5% Fogo, 14% Queimadura (65/tick) e +14% do golpe físico convertido em Fogo extra",
			stats = { melee = 2, firePct = 5, burnChance = 14, burnDmg = 65 },
			mechanics = {
				{ kind = "hybrid_split", id = "fireheart_17", fromType = COMBAT_PHYSICALDAMAGE, toType = COMBAT_FIREDAMAGE, pct = 0.14, maxDmg = 260 }
			}
		}
	},
	[25180] = { -- Thunderheart Cuirass
		[17] = {
			power = "Couraça Voltaica",
			desc = "+2 Melee, +3% Crit Chance, +6% Resistência a Energia e 12% Cadeia Elétrica (+70)",
			stats = { melee = 2, critChance = 3, energyResPct = 6, chainShockChance = 12, chainShockDmg = 70 }
		}
	},
	[25183] = { -- Frostheart Cuirass
		[18] = {
			power = "Couraça Glacial",
			desc = "+2 Shielding, +4% Redução, 16% Lentidão ao atacar e Contra-Golpe Gélido com Slow ao bloquear (ICD 2.4s)",
			stats = { shielding = 2, reductionPct = 4, frostSlowChance = 16, frostSlowPct = 28 },
			mechanics = {
				{ kind = "shield_counter", id = "frostheart_18", dmgType = COMBAT_ICEDAMAGE, baseDmg = 55, scaleMult = 2.0, applySlow = true, icdMs = 2400, effect = CONST_ME_ICETORNADO }
			}
		}
	},
	[18404] = { -- Prismatic Armor
		[16] = {
			power = "Malha Prismática",
			desc = "+200 Max HP, +4% Redução de Dano, +4% Esquiva e esquivar gera Barreira de 6% Max HP (ICD 7s)",
			stats = { maxHp = 200, reductionPct = 4, dodgePct = 4 },
			mechanics = {
				{ kind = "barrier", id = "prismarm_16", trigger = "on_dodge", pctMaxHp = 6, durationMs = 4000, icdMs = 7000 }
			}
		}
	},

	[2472] = { -- Magic Plate Armor
		[17] = {
			power = "Placa Sanguínea",
			desc = "+2 Melee, +220 Max HP, +3% Life Leech e +100 HP ao abater inimigos (ICD 1.2s)",
			stats = { melee = 2, maxHp = 220, lifeLeech = 3, killHealHp = 100 }
		},
		[18] = {
			power = "Armadura Rúnica",
			desc = "+250 Max HP, +5% Redução e sofrer dano gera Barreira Rúnica de 7% Max HP (ICD 9s)",
			stats = { maxHp = 250, reductionPct = 5 },
			mechanics = {
				{ kind = "barrier", id = "mpa_18", trigger = "on_hurt", pctMaxHp = 7, durationMs = 4500, icdMs = 9000, effect = CONST_ME_MAGIC_BLUE }
			}
		}
	},
	[2503] = { -- Dwarven Armor
		[16] = {
			power = "Cota Anã",
			desc = "+180 Max HP, +4% Redução, +7% Resistência Física e +6% Defesa HP Baixo",
			stats = { maxHp = 180, reductionPct = 4, physResPct = 7, lowHpDefPct = 6 }
		},
		[17] = {
			power = "Aço da Montanha",
			desc = "+160 Max HP, +3% Redução, +6% Resistência Física e +5% dano corpo a corpo (<=1 SQM)",
			stats = { maxHp = 160, reductionPct = 3, physResPct = 6, closeRangePct = 5 }
		}
	},
	[15489] = { -- Calopteryx Cape
		[12] = {
			power = "Asas do Vazio",
			desc = "+1 ML, +15 Velocidade, +3% Esquiva e +6% Eficiência de Mana Shield",
			stats = { ml = 1, speed = 15, dodgePct = 3, manaShieldEffPct = 6 }
		},
		[13] = {
			power = "Casulo Quitinado",
			desc = "+1 ML, +5% Cura, +5% Terra e +7% Resistência a Gelo",
			stats = { ml = 1, healAmpPct = 5, earthPct = 5, iceResPct = 7 }
		},
		[14] = {
			power = "Manto Quitinado",
			desc = "+1 ML, +5% Gelo, +15 Velocidade e 18% de Lentidão (28%) ao acertar",
			stats = { ml = 1, icePct = 5, speed = 15, frostSlowChance = 18, frostSlowPct = 28 }
		}
	},

	-- === CALCAS ===
	[9777] = { -- Yalahari Leg Piece
		[11] = {
			power = "Postura Ígnea",
			desc = "+1 ML, +4% Fogo, +15 Velocidade e +6% dano enquanto HP <=50%",
			stats = { ml = 1, firePct = 4, speed = 15, lowHpOffPct = 6 }
		},
		[14] = {
			power = "Passo Glacial",
			desc = "+1 ML, +15 Velocidade e +7% dano à distância (>=4 SQMs)",
			stats = { ml = 1, speed = 15, sniperPct = 7 }
		}
	},
	[18400] = { -- Gill Legs
		[12] = {
			power = "Passo Umbral",
			desc = "+1 ML, +7% Eficiência de Mana Shield e +6% dano com Mana >=70%",
			stats = { ml = 1, manaShieldEffPct = 7, highManaDmgPct = 6 }
		},
		[13] = {
			power = "Raiz Firme",
			desc = "+1 ML, +5% Cura e +5% Redução em Box (<=1 SQM)",
			stats = { ml = 1, healAmpPct = 5, boxDefPct = 5 }
		}
	},
	[18405] = { -- Prismatic Legs
		[15] = {
			power = "Passo Preciso",
			desc = "+2 Distance, +4% Esquiva e ao esquivar cura 3% Max HP e ganha +20 Speed por 2.5s (ICD 2s)",
			stats = { distance = 2, dodgePct = 4 },
			mechanics = {
				{ kind = "dodge_react", id = "prismlegs_15", healGainPct = 3, hasteSpeed = 20, hasteMs = 2500, icdMs = 2000 }
			}
		},
		[16] = {
			power = "Grevas da Muralha",
			desc = "+3% Redução de Dano, +3% Esquiva e +6% Resistência Física",
			stats = { reductionPct = 3, dodgePct = 3, physResPct = 6 }
		}
	},
	[15412] = { -- Ornate Legs
		[17] = {
			power = "Postura de Carnificina",
			desc = "+2 Melee, +5% Execução e +5% dano corpo a corpo (<=1 SQM)",
			stats = { melee = 2, executePct = 5, closeRangePct = 5 }
		},
		[18] = {
			power = "Base de Ferro",
			desc = "+2 Shielding, +3% Redução de Dano e +5% Redução em Box (<=1 SQM)",
			stats = { shielding = 2, reductionPct = 3, boxDefPct = 5 }
		}
	},
	[32420] = { -- Falcon Greaves
		[17] = {
			power = "Passo do Senhor",
			desc = "+2 Melee, +4% Esquiva, +4% Execução e abates concedem +25 Velocidade por 3s (ICD 1.5s)",
			stats = { melee = 2, dodgePct = 4, executePct = 4, killHasteSpeed = 25 }
		},
		[18] = {
			power = "Grevas da Vanguarda",
			desc = "+2 Shielding, +4% Redução, +8% Defesa HP Baixo e +7% Resistência a Gelo",
			stats = { shielding = 2, reductionPct = 4, lowHpDefPct = 8, iceResPct = 7 }
		}
	},
	[30884] = { -- Gnome Legs
		[14] = {
			power = "Grevas Criogênicas",
			desc = "+1 ML, +5% Gelo, +4% Esquiva e esquivar dispara Estilhaço de Gelo no atacante (ICD 2s)",
			stats = { ml = 1, icePct = 5, dodgePct = 4 },
			mechanics = {
				{ kind = "dodge_react", id = "gnomelegs_14", counterDmg = 85, scaleStat = "ml", scaleMult = 1.0, dmgType = COMBAT_ICEDAMAGE, icdMs = 2000, effect = CONST_ME_ICEATTACK, distEffect = CONST_ANI_SMALLICE }
			}
		},
		[15] = {
			power = "Grevas Cinéticas",
			desc = "+2 Distance, +18 Velocidade, +5% Esquiva e +2% Esquiva extra com >=600 oz de Cap livre",
			stats = { distance = 2, speed = 18, dodgePct = 5, capSpeedThreshold = 600, capDodgeBonus = 2 }
		}
	},

	[2504] = { -- Dwarven Legs
		[16] = {
			power = "Passo de Granito",
			desc = "+120 Max HP, +4% Redução de Dano e +6% Resistência Física",
			stats = { maxHp = 120, reductionPct = 4, physResPct = 6 }
		},
		[18] = {
			power = "Base Inabalável",
			desc = "+2 Shielding, +3% Redução e +6% Defesa em Box (<=1 SQM)",
			stats = { shielding = 2, reductionPct = 3, boxDefPct = 6 }
		}
	},
	[11304] = { -- Zaoan Legs
		[15] = {
			power = "Passada Equilibrada",
			desc = "+1 Distance, +3% Esquiva, +10 Velocidade e +4% Resistência Física",
			stats = { distance = 1, dodgePct = 3, speed = 10, physResPct = 4 }
		},
		[17] = {
			power = "Grevas do Guerreiro",
			desc = "+2 Melee, +4% Execução (HP <=30%) e +4% Resistência Física",
			stats = { melee = 2, executePct = 4, physResPct = 4 }
		}
	},
	[15409] = { -- Depth Ocrea
		[11] = {
			power = "Grevas Ígneas",
			desc = "+1 ML, +16 Mana/s, +4% Fogo e +5% dano enquanto Mana >=70%",
			stats = { ml = 1, manaRegen = 16, firePct = 4, highManaDmgPct = 5 }
		},
		[12] = {
			power = "Fluxo Submarino",
			desc = "+1 ML, +18 Mana/s, +6% Eficiência de Mana Shield e absorver dano nele restaura 40 de Mana (ICD 2.6s)",
			stats = { ml = 1, manaRegen = 18, manaShieldEffPct = 6 },
			mechanics = {
				{ kind = "mana_shield_absorb", id = "deepocrea_12", manaRestore = 40, icdMs = 2600, effect = CONST_ME_LOSEENERGY }
			}
		}
	},
	[15490] = { -- Grasshopper Legs
		[13] = {
			power = "Salto Silvestre",
			desc = "+1 ML, +18 Velocidade, +5% Cura e +5% dano à distância (>=4 SQMs)",
			stats = { ml = 1, speed = 18, healAmpPct = 5, sniperPct = 5 }
		},
		[15] = {
			power = "Pernas Ágeis",
			desc = "+20 Velocidade, +3% Esquiva e esquivar acelera +22 Speed por 2.5s e restaura 3% Mana (ICD 2.2s)",
			stats = { speed = 20, dodgePct = 3 },
			mechanics = {
				{ kind = "dodge_react", id = "grasshopper_15", hasteSpeed = 22, hasteMs = 2500, manaGainPct = 3, icdMs = 2200 }
			}
		}
	},

	-- === BOTAS ===
	[9932] = { -- Firewalker Boots
		[11] = {
			power = "Passos de Magma",
			desc = "+15 Velocidade, +3% Esquiva, +7% Resistência a Fogo e ao esquivar ganha +25 Speed (ICD 2s)",
			stats = { speed = 15, dodgePct = 3, fireResPct = 7 },
			mechanics = {
				{ kind = "dodge_react", id = "firewalker_11", hasteSpeed = 25, hasteMs = 2500, icdMs = 2000 }
			}
		}
	},
	[6132] = { -- Pair of Soft Boots
		[12] = {
			power = "Fluxo Etéreo",
			desc = "+20 Mana/s, +6% Eficiência de Mana Shield e +1 Soul a cada 12s fora de PZ",
			stats = { manaRegen = 20, manaShieldEffPct = 6, soulRegen = 1 }
		},
		[13] = {
			power = "Fonte Contínua",
			desc = "+20 Mana/s, +6% Cura e +1 Soul a cada 12s fora de PZ",
			stats = { manaRegen = 20, healAmpPct = 6, soulRegen = 1 }
		}
	},
	[2195] = { -- Boots of Haste
		[14] = {
			power = "Vento Cortante",
			desc = "+25 Velocidade, +4% Esquiva e +12 Velocidade extra com >=400 oz de Cap livre",
			stats = { speed = 25, dodgePct = 4, capSpeedThreshold = 400, capSpeedBonus = 12 }
		},
		[15] = {
			power = "Passada do Vento",
			desc = "+20 Velocidade, +4% Esquiva e ao esquivar ganha +28 Speed + 2% Max Mana (ICD 2s)",
			stats = { speed = 20, dodgePct = 4 },
			mechanics = {
				{ kind = "dodge_react", id = "boh_15", hasteSpeed = 28, hasteMs = 2500, manaGainPct = 2, icdMs = 2000 }
			}
		}
	},
	[18406] = { -- Prismatic Boots
		[15] = {
			power = "Passada Prismática",
			desc = "+20 Velocidade, +5% Esquiva e +6% Resistência a Morte",
			stats = { speed = 20, dodgePct = 5, deathResPct = 6 }
		},
		[16] = {
			power = "Botas Refratárias",
			desc = "+16 Velocidade, +4% Esquiva e esquivar ativa Barreira de 6% Max HP (ICD 7s)",
			stats = { speed = 16, dodgePct = 4 },
			mechanics = {
				{ kind = "barrier", id = "prismboots_16", trigger = "on_dodge", pctMaxHp = 6, durationMs = 4000, icdMs = 7000 }
			}
		}
	},
	[15410] = { -- Depth Calcei
		[16] = {
			power = "Botas Abissais",
			desc = "+15 Velocidade, +4% Redução de Dano e +5% Resistência Física",
			stats = { speed = 15, reductionPct = 4, physResPct = 5 }
		},
		[18] = {
			power = "Botas da Trincheira",
			desc = "+2 Shielding, +160 Max HP, +4% Redução de Dano e +6% Redução em Box (<=1 SQM)",
			stats = { shielding = 2, maxHp = 160, reductionPct = 4, boxDefPct = 6 }
		}
	},
	[11240] = { -- Guardian Boots
		[17] = {
			power = "Passos Sangrentos",
			desc = "+15 Velocidade, +20 HP/s e abater criaturas recupera 220 HP e +25 Speed por 3s (ICD 1.5s)",
			stats = { speed = 15, hpRegen = 20, killHealHp = 220, killHasteSpeed = 25 }
		}
	},
	[2646] = { -- Golden Boots
		[16] = {
			power = "Passos Áureos",
			desc = "+200 Max HP, +4% Esquiva, +3% Redução de Dano e +5% Resistência Sagrada",
			stats = { maxHp = 200, dodgePct = 4, reductionPct = 3, holyResPct = 5 }
		},
		[18] = {
			power = "Grevas Douradas",
			desc = "+250 Max HP, +2 Shielding, +4% Reflexão e +6% Dano Sagrado em golpes e retaliações",
			stats = { maxHp = 250, shielding = 2, reflectPct = 4, holyPct = 6 }
		}
	},
	[12646] = { -- Draken Boots
		[15] = {
			power = "Botas do Falcoeiro",
			desc = "+22 Velocidade, +4% Esquiva e +7% dano à distância (>=4 SQMs)",
			stats = { speed = 22, dodgePct = 4, sniperPct = 7 }
		},
		[17] = {
			power = "Botas Carmesins",
			desc = "+20 Velocidade, +4% Esquiva e 20% chance de Golpe Eco Veloz (35% dano físico, ICD 2.3s)",
			stats = { speed = 20, dodgePct = 4 },
			mechanics = {
				{ kind = "echo_strike", id = "drakenboots_17", chance = 20, pctOfHit = 0.35, dmgType = COMBAT_PHYSICALDAMAGE, delayMs = 150, icdMs = 2300, maxDmg = 410, effect = CONST_ME_HITAREA }
			}
		}
	},

	[7891] = { -- Magma Boots
		[11] = {
			power = "Passo Vulcânico",
			desc = "+12 Velocidade, +5% Fogo, 14% Queimadura (60/tick) e +5% Potência de DoT",
			stats = { speed = 12, firePct = 5, burnChance = 14, burnDmg = 60, dotAmpPct = 5 }
		},
		[17] = {
			power = "Rastro Ardente",
			desc = "+15 Velocidade, +4% Físico e 4 golpes liberam Explosão de Fogo em área (ICD 5s)",
			stats = { speed = 15, physicalPct = 4 },
			mechanics = {
				{ kind = "charge", id = "magmaboots_17", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 5000, climaxType = "area_burst", dmgType = COMBAT_FIREDAMAGE, baseDmg = 105, scaleStat = "melee", scaleMult = 1.4, effect = CONST_ME_FIREAREA }
			}
		}
	},
	[25412] = { -- Treader of Torment
		[17] = {
			power = "Marcha do Tormento",
			desc = "+15 Velocidade, +2 Melee, +5% dano enquanto HP <=50% e +3% Life Leech",
			stats = { speed = 15, melee = 2, lowHpOffPct = 5, lifeLeech = 3 }
		},
		[18] = {
			power = "Solado de Ferro",
			desc = "+12 Velocidade, +4% Redução de Dano, +4% Reflexão e +6% Defesa em Box",
			stats = { speed = 12, reductionPct = 4, reflectPct = 4, boxDefPct = 6 }
		}
	},

	-- === ANEIS ===
	[2123] = { -- Ring of the Sky
		[13] = {
			power = "Aliança Celeste",
			desc = "+2 ML, +6% Cura e lançar curas reembolsa 45 de Mana (ICD 2.5s)",
			stats = { ml = 2, healAmpPct = 6 },
			mechanics = {
				{ kind = "mana_refund", id = "ringsky_13", trigger = "heal", refundMana = 45, icdMs = 2500 }
			}
		},
		[11] = {
			power = "Anel do Sol Nascente",
			desc = "+2 ML, +5% Fogo e 4 ataques acumulam Carga Solar detonando Clarão de Fogo no alvo",
			stats = { ml = 2, firePct = 5 },
			mechanics = {
				{ kind = "charge", id = "ringsky_11", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6000, climaxIcdMs = 4500, climaxType = "burst", dmgType = COMBAT_FIREDAMAGE, baseDmg = 135, scaleStat = "ml", scaleMult = 1.6, effect = CONST_ME_FIREATTACK }
			}
		}
	},
	[29003] = { -- Butterfly Ring
		[14] = {
			power = "Vórtice Borboleta",
			desc = "+1 ML, +4% Gelo, +4% Esquiva e ao esquivar ganha +26 Velocidade por 2.5s (ICD 2s)",
			stats = { ml = 1, icePct = 4, dodgePct = 4 },
			mechanics = {
				{ kind = "dodge_react", id = "butterfly_14", hasteSpeed = 26, hasteMs = 2500, icdMs = 2000 }
			}
		},
		[13] = {
			power = "Asas da Primavera",
			desc = "+1 ML, +6% Cura e abates recuperam 120 Mana e concedem +20 Velocidade por 3s (ICD 1.5s)",
			stats = { ml = 1, healAmpPct = 6, killHealMana = 120, killHasteSpeed = 20 }
		}
	},
	[2169] = { -- Time Ring
		[15] = {
			power = "Pulso Temporal",
			desc = "+20 Velocidade, +3% Crit Chance e 20% chance de Disparo Eco (36% dano físico, ICD 2.3s)",
			stats = { speed = 20, critChance = 3 },
			mechanics = {
				{ kind = "echo_strike", id = "timering_15", chance = 20, pctOfHit = 0.36, dmgType = COMBAT_PHYSICALDAMAGE, delayMs = 150, icdMs = 2300, maxDmg = 420, effect = CONST_ME_HITAREA }
			}
		},
		[14] = {
			power = "Distorção Temporal",
			desc = "+18 Velocidade, +4% Esquiva e 20% chance de Eco Glacial (36% dano em Ice, ICD 2.3s)",
			stats = { speed = 18, dodgePct = 4 },
			mechanics = {
				{ kind = "echo_strike", id = "timering_14", chance = 20, pctOfHit = 0.36, dmgType = COMBAT_ICEDAMAGE, delayMs = 150, icdMs = 2300, maxDmg = 420, effect = CONST_ME_ICEATTACK }
			}
		}
	},
	[18408] = { -- Prismatic Ring
		[16] = {
			power = "Selo Inquebrável",
			desc = "+3% Redução de Dano, +4% Esquiva e +6% Resistência a Energia",
			stats = { reductionPct = 3, dodgePct = 4, energyResPct = 6 }
		},
		[18] = {
			power = "Círculo Guardião",
			desc = "+4% Redução, +8% Defesa HP Baixo e golpes fortes geram Barreira de 7% Max HP (ICD 8s)",
			stats = { reductionPct = 4, lowHpDefPct = 8 },
			mechanics = {
				{ kind = "barrier", id = "prismring_18", trigger = "on_hurt", minHitPct = 4, pctMaxHp = 7, durationMs = 4500, icdMs = 8000, effect = CONST_ME_MAGIC_BLUE }
			}
		}
	},
	[26185] = { -- Ring of Blue Plasma
		[11] = {
			power = "Sinete Ígneo",
			desc = "+2 ML, +4% Crit Chance e +8% dano enquanto Mana >=70%",
			stats = { ml = 2, critChance = 4, highManaDmgPct = 8 }
		},
		[12] = {
			power = "Sinete Umbral",
			desc = "+2 ML, +4% Morte e impactos absorvidos por Utamo Vita restauram 50 Mana (ICD 2.5s)",
			stats = { ml = 2, deathPct = 4 },
			mechanics = {
				{ kind = "mana_shield_absorb", id = "blueplasma_12", manaRestore = 50, icdMs = 2500, effect = CONST_ME_LOSEENERGY }
			}
		}
	},
	[26187] = { -- Ring of Green Plasma
		[13] = {
			power = "Sinete Vital",
			desc = "+1 ML, +7% Cura, +15 Mana/s e golpes diretos curam aliado próximo (ICD 4.5s)",
			stats = { ml = 1, healAmpPct = 7, manaRegen = 15 },
			mechanics = {
				{ kind = "ally_pulse", id = "greenplasma_13", trigger = "hit", radius = 4, healBase = 110, scaleStat = "ml", scaleMult = 1.3, soloFactor = 0.5, icdMs = 4500, effect = CONST_ME_MAGIC_GREEN }
			}
		},
		[15] = {
			power = "Sinete da Precisão",
			desc = "+3 Distance, +4% Crit Chance, +12 Velocidade e disparos aplicam Marca Sagrada (+8% vuln 4s)",
			stats = { distance = 3, critChance = 4, speed = 12 },
			mechanics = {
				{ kind = "elemental_mark", id = "greenplasma_15", markKind = "holy", bonusPct = 8, durationSec = 4, icdMs = 3500, effect = CONST_ME_HOLYDAMAGE }
			}
		}
	},
	[26189] = { -- Ring of Red Plasma
		[16] = {
			power = "Sinete do Bastião",
			desc = "+2 Distance, +3% Redução de Dano, +3% Esquiva e +5% Redução em Box (<=1 SQM)",
			stats = { distance = 2, reductionPct = 3, dodgePct = 3, boxDefPct = 5 }
		},
		[17] = {
			power = "Sinete da Carnificina",
			desc = "+3 Melee, +10% Crit Dano, +6% dano vs alvos com DoT e 12% Sangramento (65/tick)",
			stats = { melee = 3, critDamage = 10, dotAmpPct = 6, bleedChance = 12, bleedDmg = 65 }
		}
	},
	[22516] = { -- Ring of Ending
		[12] = {
			power = "Elo da Entropia",
			desc = "+2 ML, 14% Maldição (70/tick) e abates drenam 160 Mana com 35% chance de +1 Soul (ICD 12s)",
			stats = { ml = 2, curseChance = 14, curseDmg = 70, killHealMana = 160, killSoulChance = 35 }
		},
		[17] = {
			power = "Banda da Finalidade",
			desc = "+2 Melee, +8% Penetração e +8% dano enquanto HP <=50% (Pacto: +5% dano sofrido)",
			stats = { melee = 2, armorPenPct = 8, lowHpOffPct = 8, berserkTakenPct = 5 }
		}
	},
	[2164] = { -- Might Ring
		[18] = {
			power = "Dedo da Égide",
			desc = "+3% Redução e Último Bastião: abaixo de 28% HP mitiga 35% do golpe + Barreira 11% Max HP (ICD 50s)",
			stats = { reductionPct = 3 },
			mechanics = {
				{ kind = "last_stand", id = "might_18", thresholdPct = 28, hitMitigatePct = 35, barrierPct = 11, cleanse = true, icdMs = 50000, effect = CONST_ME_HOLYAREA }
			}
		},
		[16] = {
			power = "Anel da Resistência",
			desc = "+4% Redução de Dano, +7% Defesa HP Baixo e +6% Resistência Física",
			stats = { reductionPct = 4, lowHpDefPct = 7, physResPct = 6 }
		}
	},

	[6300] = { -- Death Ring
		[12] = {
			power = "Anel do Ocaso",
			desc = "+5% Morte, +5% Execução (HP <=30%), +60 Mana ao abater e +6% Potência de DoT",
			stats = { deathPct = 5, executePct = 5, killHealMana = 60, dotAmpPct = 6 }
		},
		[17] = {
			power = "Selo da Ceifa",
			desc = "+4% Execução, +3% Crit Chance, +80 HP ao abater e +10% Fúria por 4s ao usar poções (ICD 8s)",
			stats = { executePct = 4, critChance = 3, killHealHp = 80, potionFuryPct = 10 }
		}
	},

	-- === AMULETOS ===
	[8266] = { -- Koshei's Ancient Amulet
		[12] = {
			power = "Pacto da Filactéria",
			desc = "+6% Morte, +3% Sifão de Mana e Último Bastião abaixo de 28% HP mitiga 35% + Barreira 10% (ICD 50s)",
			stats = { deathPct = 6, siphonManaPct = 3 },
			mechanics = {
				{ kind = "last_stand", id = "koshei_12", thresholdPct = 28, hitMitigatePct = 35, barrierPct = 10, cleanse = false, icdMs = 50000, effect = CONST_ME_MORTAREA }
			}
		}
	},
	[26182] = { -- Collar of Blue Plasma
		[11] = {
			power = "Poço de Mana",
			desc = "+2 ML, +250 Max Mana, +10% Poções e usar poção concede +140 Mana extra (ICD 8s)",
			stats = { ml = 2, maxMana = 250, potionAmpPct = 10, potionExtraMana = 140 }
		},
		[15] = {
			power = "Amuleto Astral",
			desc = "+2 Distance, +4% Dano Sagrado extra, +10% Poções e usar poção restaura +120 Mana (ICD 8s)",
			stats = { distance = 2, holyProcPct = 4, potionAmpPct = 10, potionExtraMana = 120 }
		}
	},
	[26199] = { -- Collar of Green Plasma
		[13] = {
			power = "Infusão Esmeralda",
			desc = "+1 ML, +8% Cura, +12% Poções e usar poção purifica 1 condição negativa (ICD 8s)",
			stats = { ml = 1, healAmpPct = 8, potionAmpPct = 12, potionCleanse = true }
		}
	},
	[18402] = { -- Gill Necklace
		[14] = {
			power = "Colar das Marés",
			desc = "+1 ML, +5% Gelo, +10% Poções e usar poção cria Barreira Glacial de 6% Max HP (ICD 8s)",
			stats = { ml = 1, icePct = 5, potionAmpPct = 10, potionBarrierPct = 6 }
		}
	},
	[30800] = { -- Foxtail Amulet
		[16] = {
			power = "Guarda da Raposa",
			desc = "+4% Redução, +3% Esquiva, +8% Poções e usar poção concede +20 Velocidade por 3.5s (ICD 8s)",
			stats = { reductionPct = 4, dodgePct = 3, potionAmpPct = 8, potionSpeed = 20 }
		},
		[18] = {
			power = "Bastião Vulpino",
			desc = "+2 Shielding, +4% Redução de Dano, +4% Reflexão e +8% Resistência Física",
			stats = { shielding = 2, reductionPct = 4, reflectPct = 4, physResPct = 8 }
		}
	},
	[26184] = { -- Collar of Red Plasma
		[17] = {
			power = "Coração Rubro",
			desc = "+2 Melee, +3% Life Leech, +12% Poções e usar poção ativa +8% Fúria por 4s (ICD 8s)",
			stats = { melee = 2, lifeLeech = 3, potionAmpPct = 12, potionFuryPct = 8 }
		}
	},
	[25423] = { -- Ferumbras' Amulet
		[11] = {
			power = "Relíquia Pírica",
			desc = "+2 ML, +5% Fogo, +3% Mana Leech e ataques reembolsam 50 Mana (ICD 2.2s)",
			stats = { ml = 2, firePct = 5, manaLeech = 3 },
			mechanics = {
				{ kind = "mana_refund", id = "feruamu_11", trigger = "attack", refundMana = 50, icdMs = 2200 }
			}
		},
		[12] = {
			power = "Relíquia Sombria",
			desc = "+2 ML, +10% Eficiência de Mana Shield, +3% Mana Leech e +7% Resistência a Morte",
			stats = { ml = 2, manaShieldEffPct = 10, manaLeech = 3, deathResPct = 7 }
		}
	},
	[23554] = { -- Glooth Amulet
		[13] = {
			power = "Catalisador Alquímico",
			desc = "+14% Poções, +6% Cura e usar poção restaura +240 HP extra (ICD 8s)",
			stats = { potionAmpPct = 14, healAmpPct = 6, potionExtraHp = 240 }
		},
		[14] = {
			power = "Frasco Criogênico",
			desc = "+14% Poções, +4% Gelo e usar poção restaura +140 Mana extra (ICD 8s)",
			stats = { potionAmpPct = 14, icePct = 4, potionExtraMana = 140 }
		}
	},
	[15403] = { -- Necklace of the Deep
		[14] = {
			power = "Pérola Abissal",
			desc = "+10% Eficiência de Mana Shield, +4% Gelo e +8% Resistência a Gelo",
			stats = { manaShieldEffPct = 10, icePct = 4, iceResPct = 8 }
		},
		[18] = {
			power = "Baluarte Abissal",
			desc = "+200 Max HP, +4% Redução de Dano, +10% Defesa HP Baixo e +6% Resistência a Morte",
			stats = { maxHp = 200, reductionPct = 4, lowHpDefPct = 10, deathResPct = 6 }
		}
	},
	[18407] = { -- Prismatic Necklace
		[15] = {
			power = "Talismã Prismático",
			desc = "+2 Distance, +4% Esquiva, +15 Velocidade e esquivar ativa Barreira de Luz de 6% Max HP (ICD 7s)",
			stats = { distance = 2, dodgePct = 4, speed = 15 },
			mechanics = {
				{ kind = "barrier", id = "prismneck_15", trigger = "on_dodge", pctMaxHp = 6, durationMs = 4000, icdMs = 7000, effect = CONST_ME_HOLYDAMAGE }
			}
		},
		[16] = {
			power = "Talismã Sentinela",
			desc = "+4% Redução de Dano, +8% Defesa HP Baixo, +10% Poções e usar poção gera Barreira de 6% Max HP (ICD 8s)",
			stats = { reductionPct = 4, lowHpDefPct = 8, potionAmpPct = 10, potionBarrierPct = 6 }
		}
	},

	[10219] = { -- Sacred Tree Amulet
		[13] = {
			power = "Bênção da Árvore Sagrada",
			desc = "+6% Cura, +5% Terra e golpe letal <30% HP ativa Último Suspiro com Barreira de 10% Max HP (ICD 50s)",
			stats = { healAmpPct = 6, earthPct = 5 },
			mechanics = {
				{ kind = "last_stand", id = "sacredtree_13", thresholdPct = 30, hitMitigatePct = 30, barrierPct = 10, cleanse = true, icdMs = 50000, effect = CONST_ME_PLANTATTACK }
			}
		},
		[16] = {
			power = "Escudo de Seiva",
			desc = "+4% Redução, +7% Resistência a Terra e sofrer dano forte gera Barreira de 6% Max HP (ICD 9s)",
			stats = { reductionPct = 4, earthResPct = 7 },
			mechanics = {
				{ kind = "barrier", id = "sacredtree_16", trigger = "on_hurt", pctMaxHp = 6, durationMs = 4500, icdMs = 9000, effect = CONST_ME_GREEN_RINGS }
			}
		}
	},

	-- === MOCHILAS ===
	[18394] = { -- Crystal Backpack
		[11] = {
			power = "Alforje de Alquimia",
			desc = "-22% Peso na mochila, +10% Poções e usar poção concede +7% Dano por 4s (ICD 8s)",
			stats = { bagWeightReductionPct = 22, potionAmpPct = 10, potionFuryPct = 7 }
		},
		[14] = {
			power = "Bolsa Cristalina",
			desc = "-22% Peso na mochila, +10% Poções e usar poção restaura +140 Mana extra (ICD 8s)",
			stats = { bagWeightReductionPct = 22, potionAmpPct = 10, potionExtraMana = 140 }
		}
	},
	[10521] = { -- Moon Backpack
		[12] = {
			power = "Alforje Lunar",
			desc = "-24% Peso na mochila, +18 Mana/s e abates restauram 130 Mana com 30% chance de +1 Soul (ICD 12s)",
			stats = { bagWeightReductionPct = 24, manaRegen = 18, killHealMana = 130, killSoulChance = 30 }
		},
		[14] = {
			power = "Bolsa do Plenilúnio",
			desc = "-24% Peso na mochila, +16 Mana/s e +14 Velocidade extra com >=500 oz de Cap livre",
			stats = { bagWeightReductionPct = 24, manaRegen = 16, capSpeedThreshold = 500, capSpeedBonus = 14 }
		}
	},
	[2365] = { -- Backpack of Holding
		[13] = {
			power = "Espaço Dimensional",
			desc = "-30% Peso na mochila, +180 Max Mana e +12% Potência de Poções",
			stats = { bagWeightReductionPct = 30, maxMana = 180, potionAmpPct = 12 }
		},
		[16] = {
			power = "Bolsa de Provisões",
			desc = "-30% Peso na mochila, +12% Poções e usar poção restaura +220 HP e limpa 1 condição (ICD 8s)",
			stats = { bagWeightReductionPct = 30, potionAmpPct = 12, potionExtraHp = 220, potionCleanse = true }
		}
	},
	[10518] = { -- Demon Backpack
		[17] = {
			power = "Mochila de Campanha",
			desc = "-26% Peso na mochila, +10% Poções e abates ativam Sede de Sangue (+220 HP e +20 Speed por 3s)",
			stats = { bagWeightReductionPct = 26, potionAmpPct = 10, killHealHp = 220, killHasteSpeed = 20 }
		},
		[18] = {
			power = "Mochila de Suprimentos",
			desc = "-26% Peso na mochila, +25 HP/s e usar poção gera Barreira de 6% Max HP (ICD 8s)",
			stats = { bagWeightReductionPct = 26, hpRegen = 25, potionBarrierPct = 6 }
		}
	},
	[26181] = { -- Energetic Backpack
		[12] = {
			power = "Condutor Portátil",
			desc = "-26% Peso na mochila, +20 Mana/s e usar poção concede +22 Velocidade por 3.5s (ICD 8s)",
			stats = { bagWeightReductionPct = 26, manaRegen = 20, potionSpeed = 22 }
		},
		[15] = {
			power = "Alforje Cinético",
			desc = "-26% Peso na mochila, +12 Velocidade e +14 Speed +2% Esquiva com >=700 oz de Cap livre",
			stats = { bagWeightReductionPct = 26, speed = 12, capSpeedThreshold = 700, capSpeedBonus = 14, capDodgeBonus = 2 }
		}
	},
	[33318] = { -- Book Backpack
		[11] = {
			power = "Biblioteca Portátil",
			desc = "-25% Peso na mochila, +1 ML, +15 Mana/s e +1 Soul a cada 12s fora de PZ",
			stats = { bagWeightReductionPct = 25, ml = 1, manaRegen = 15, soulRegen = 1 }
		},
		[14] = {
			power = "Tomo de Viagem",
			desc = "-25% Peso na mochila, +12% Poções e usar poção purifica 1 condição negativa (ICD 8s)",
			stats = { bagWeightReductionPct = 25, potionAmpPct = 12, potionCleanse = true }
		}
	},
	[27061] = { -- Pillow Backpack
		[13] = {
			power = "Descanso Portátil",
			desc = "-24% Peso na mochila, +6% Cura, +18 Mana/s e usar poção restaura +180 HP extra (ICD 8s)",
			stats = { bagWeightReductionPct = 24, healAmpPct = 6, manaRegen = 18, potionExtraHp = 180 }
		},
		[18] = {
			power = "Alívio de Batalha",
			desc = "-24% Peso na mochila, +28 HP/s e usar poção purifica 1 condição e restaura +260 HP (ICD 8s)",
			stats = { bagWeightReductionPct = 24, hpRegen = 28, potionCleanse = true, potionExtraHp = 260 }
		}
	},
	[29080] = { -- Blossom Bag
		[13] = {
			power = "Bolsa Botânica",
			desc = "-26% Peso na mochila, +14% Poções e usar poção concede +180 HP e +130 Mana extras (ICD 8s)",
			stats = { bagWeightReductionPct = 26, potionAmpPct = 14, potionExtraHp = 180, potionExtraMana = 130 }
		},
		[15] = {
			power = "Bolsa de Ervas",
			desc = "-26% Peso na mochila, +12% Poções e abater criaturas concede +22 Speed e 100 Mana (ICD 1.5s)",
			stats = { bagWeightReductionPct = 26, potionAmpPct = 12, killHasteSpeed = 22, killHealMana = 100 }
		}
	},

	[10522] = { -- Crown Backpack
		[15] = {
			power = "Mochila da Coroa",
			desc = "Reduz peso na mochila em 15%, +15% Cura de Poções e poções purificam 1 DoT/Paralyze (ICD 8s)",
			stats = { bagWeightReductionPct = 15, potionAmpPct = 15, potionCleanse = true }
		},
		[18] = {
			power = "Provisão Real",
			desc = "Reduz peso na mochila em 16%, +15% Cura de Poções e poções dão +120 HP e Barreira 5% Max HP (ICD 8s)",
			stats = { bagWeightReductionPct = 16, potionAmpPct = 15, potionExtraHp = 120, potionBarrierPct = 5 }
		}
	},

	-- === EXTRAS ===
	[29213] = { -- Shining Sun Catcher
		[11] = {
			power = "Prisma Solar",
			desc = "+5% Fogo, +5% Resistência a Fogo e 4 ataques liberam Clarão Solar 3x3 em chamas",
			stats = { firePct = 5, fireResPct = 5 },
			mechanics = {
				{ kind = "charge", id = "suncatcher_11", trigger = "hit", maxStacks = 4, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 4500, climaxType = "area_burst", dmgType = COMBAT_FIREDAMAGE, baseDmg = 120, scaleStat = "ml", scaleMult = 1.5, effect = CONST_ME_FIREAREA }
			}
		},
		[15] = {
			power = "Prisma Radiante",
			desc = "+4% Dano Sagrado extra, +3% Esquiva e disparos aplicam Marca Sagrada (+8% vuln 4s)",
			stats = { holyProcPct = 4, dodgePct = 3 },
			mechanics = {
				{ kind = "elemental_mark", id = "suncatcher_15", markKind = "holy", bonusPct = 8, durationSec = 4, icdMs = 3500, effect = CONST_ME_HOLYDAMAGE }
			}
		}
	},
	[29212] = { -- Gleaming Starlight Vial
		[12] = {
			power = "Frasco Estelar",
			desc = "+4% Morte, +8% Eficiência de Mana Shield e 3 golpes sofridos ativam Surto de +5% Max Mana",
			stats = { deathPct = 4, manaShieldEffPct = 8 },
			mechanics = {
				{ kind = "charge", id = "starlight_12", trigger = "hurt", maxStacks = 3, stackIcdMs = 800, durationMs = 7000, climaxIcdMs = 5000, climaxType = "mana_surge", manaPct = 5, effect = CONST_ME_MAGIC_BLUE }
			}
		},
		[14] = {
			power = "Frasco Boreal",
			desc = "+5% Gelo, +16 Mana/s e feitiços reembolsam 45 de Mana (ICD 2.2s)",
			stats = { icePct = 5, manaRegen = 16 },
			mechanics = {
				{ kind = "mana_refund", id = "starlight_14", trigger = "attack", refundMana = 45, icdMs = 2200 }
			}
		}
	},
	[29211] = { -- Lit Moon Mirror
		[16] = {
			power = "Espelho Lunar",
			desc = "+8% Defesa HP Baixo, +3% Esquiva e bloqueios melee disparam Raio Lunar Sagrado (ICD 2.2s)",
			stats = { lowHpDefPct = 8, dodgePct = 3 },
			mechanics = {
				{ kind = "shield_counter", id = "moonmirror_16", dmgType = COMBAT_HOLYDAMAGE, baseDmg = 55, scaleMult = 2.1, icdMs = 2200, effect = CONST_ME_HOLYDAMAGE }
			}
		},
		[18] = {
			power = "Espelho Prateado",
			desc = "+4% Reflexão Física, +3% Redução e 3 bloqueios geram Barreira Prateada de 8% Max HP",
			stats = { reflectPct = 4, reductionPct = 3 },
			mechanics = {
				{ kind = "charge", id = "moonmirror_18", trigger = "hurt", maxStacks = 3, stackIcdMs = 800, durationMs = 6500, climaxIcdMs = 5500, climaxType = "barrier", barrierPct = 8, effect = CONST_ME_HOLYDAMAGE }
			}
		}
	},
	[2361] = { -- Frozen Starlight
		[12] = {
			power = "Estrela do Éter",
			desc = "+1 ML, +18 Mana/s, +4% Energia e ataques reembolsam 35 de Mana com Mana <65% (ICD 2.4s)",
			stats = { ml = 1, manaRegen = 18, energyPct = 4 },
			mechanics = {
				{ kind = "mana_refund", id = "starlightf_12", trigger = "attack", maxManaBelowPct = 65, refundMana = 35, icdMs = 2400 }
			}
		},
		[14] = {
			power = "Luz Estelar Glacial",
			desc = "+1 ML, +16 Mana/s, +5% Gelo e +6% dano enquanto Mana >=70%",
			stats = { ml = 1, manaRegen = 16, icePct = 5, highManaDmgPct = 6 }
		}
	},
	[21695] = { -- Sun Mirror
		[11] = {
			power = "Espelho Solar",
			desc = "+1 ML, +5% Fogo, +5% Resistência a Fogo e Marca Solar amplifica dano em +7% por 4s (ICD 3.8s)",
			stats = { ml = 1, firePct = 5, fireResPct = 5 },
			mechanics = {
				{ kind = "elemental_mark", id = "sunmirror_11", markKind = "fire", bonusPct = 7, durationSec = 4, icdMs = 3800, effect = CONST_ME_HITBYFIRE }
			}
		},
		[15] = {
			power = "Reflexo Dourado",
			desc = "+5% Proc Sagrado, +6% Resistência a Sagrado e acertos curam aliado próximo ou 50% em si (ICD 4.5s)",
			stats = { holyProcPct = 5, holyResPct = 6 },
			mechanics = {
				{ kind = "ally_pulse", id = "sunmirror_15", trigger = "hit", radius = 4, healBase = 100, scaleStat = "distance", scaleMult = 1.1, soloFactor = 0.5, icdMs = 4500, effect = CONST_ME_HOLYAREA }
			}
		}
	}
}

-- Variantes ativas / aliases para itens com tempo de uso ou brilho
SuperPromotions.AFFINITY_ALIASES = {
	[2640]  = 6132,  -- Soft Boots ativa
	[2206]  = 2169,  -- Time Ring ativo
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
	[6301]  = 6300,  -- Death Ring ativo
	[29034] = 29213, -- Sun Catcher base
	[29035] = 29213  -- Sun Catcher carregado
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
			barrier = { amount = 0, untilMs = 0, durationMs = 4500 },
			lastActiveCombatMs = 0,
			lastSigCheckMs = 0,
			lastSoulTickAt = 0,
			capBonusActive = false,
			capDodgeBonus = 0,
			potionFuryUntilMs = 0,
			potionFuryPct = 0
		}
		SuperPromotions.combatState[pid] = st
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
	if s.ml then acc.ml = acc.ml + s.ml end
	if s.melee then
		acc.sword = acc.sword + s.melee
		acc.axe = acc.axe + s.melee
		acc.club = acc.club + s.melee
	end
	if s.sword then acc.sword = acc.sword + s.sword end
	if s.axe then acc.axe = acc.axe + s.axe end
	if s.club then acc.club = acc.club + s.club end
	if s.distance then acc.distance = acc.distance + s.distance end
	if s.shielding then acc.shielding = acc.shielding + s.shielding end
	if s.maxHp then acc.maxHp = acc.maxHp + s.maxHp end
	if s.maxMana then acc.maxMana = acc.maxMana + s.maxMana end
	if s.hpRegen then acc.hpRegen = acc.hpRegen + s.hpRegen end
	if s.manaRegen then acc.manaRegen = acc.manaRegen + s.manaRegen end
	if s.soulRegen then acc.soulRegen = acc.soulRegen + s.soulRegen end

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
	if pStats.healAmpPct then acc.healAmpPct = acc.healAmpPct + pStats.healAmpPct end
	if pStats.holyProcPct then acc.holyProcPct = acc.holyProcPct + pStats.holyProcPct end
	if pStats.siphonManaPct then acc.siphonManaPct = acc.siphonManaPct + pStats.siphonManaPct end
	if pStats.executePct then acc.executePct = acc.executePct + pStats.executePct end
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
	elseif m.climaxType == "mana_surge" then
		local mGain = math.max(40, math.floor(player:getMaxMana() * ((m.manaPct or 5) / 100)))
		player:addMana(mGain)
		player:getPosition():sendMagicEffect(m.effect or CONST_ME_MAGIC_BLUE)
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
			local fireBonus = stats.firePct or 0
			if attacker:getStorageValue(stStorage.infernoPhoenixUntil) >= now then
				fireBonus = fireBonus + 12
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
				execBonus = execBonus + 14
				leechBonus = 5
			end
			local holyProcBonus = stats.holyProcPct or 0
			if attacker:getStorageValue(stStorage.holyValorUntil) >= now then
				holyProcBonus = holyProcBonus + 8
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
					physBonus = physBonus + 10
				end
				if physBonus > 0 then
					mult = mult + (physBonus / 100)
				end
			end

			if execBonus > 0 and target ~= attacker and target:getHealth() <= math.floor(target:getMaxHealth() * 0.4) then
				mult = mult + (execBonus / 100)
			end

			local mark = SuperPromotions.activeMarks[target:getId()]
			if mark and mark.untilTs >= now then
				if mark.kind == "fire" and typePrimary == COMBAT_FIREDAMAGE then
					mult = mult + (mark.pct or 10) / 100
				elseif mark.kind == "death" and (typePrimary == COMBAT_DEATHDAMAGE or typePrimary == COMBAT_ENERGYDAMAGE) then
					mult = mult + (mark.pct or 10) / 100
				elseif mark.kind == "holy" and (typePrimary == COMBAT_HOLYDAMAGE or typePrimary == COMBAT_PHYSICALDAMAGE) then
					mult = mult + (mark.pct or 8) / 100
				elseif mark.kind == "ice" and typePrimary == COMBAT_ICEDAMAGE then
					mult = mult + (mark.pct or 8) / 100
				elseif mark.kind == "earth" and typePrimary == COMBAT_EARTHDAMAGE then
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
				if stats.poisonChance > 0 and typePrimary == COMBAT_EARTHDAMAGE and (attState.cds["dot_poison"] or 0) <= nowMs then
					if math.random(1, 100) <= stats.poisonChance then
						attState.cds["dot_poison"] = nowMs + 1600
						applyAffinityDot(target, aid, CONDITION_POISON, stats.poisonDmg, CONST_ME_GREEN_RINGS, isPvP)
						sendAffinityHudBuff(attacker, { k = "dot_poison", name = "Veneno Oculto", info = stats.poisonDmg .. "/tick", dur = 1600, cat = "off" })
					end
				end
				if stats.curseChance > 0 and (typePrimary == COMBAT_DEATHDAMAGE or typePrimary == COMBAT_ENERGYDAMAGE) and (attState.cds["dot_curse"] or 0) <= nowMs then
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

			if target:getStorageValue(stStorage.voidAegisUntil) >= now then totalReduction = totalReduction + 18 end
			if target:getStorageValue(stStorage.wardenWardUntil) >= now then totalReduction = totalReduction + 15 end
			if target:getStorageValue(stStorage.templarBastionUntil) >= now then totalReduction = totalReduction + 20 end
			if target:getStorageValue(stStorage.frostArmorUntil) >= now then totalReduction = totalReduction + 15 end
			if target:getStorageValue(stStorage.ironStanceUntil) >= now then totalReduction = totalReduction + 18 end
			if target:getStorageValue(stStorage.templarCitadelUntil) >= now then totalReduction = totalReduction + 18 end

			if totalReduction > 0 then
				totalReduction = math.min(caps.reductionTotalMax, totalReduction)
				local factor = 1 - (totalReduction / 100)
				if damagePrimary > 0 then damagePrimary = math.max(1, math.floor(damagePrimary * factor)) end
				if damageSecondary > 0 then damageSecondary = math.max(1, math.floor(damageSecondary * factor)) end
			end

			local dmgAmpTaken = stats.berserkTakenPct or 0
			if target:getStorageValue(stStorage.voidPactUntil) >= now then dmgAmpTaken = dmgAmpTaken + 10 end
			if target:getStorageValue(stStorage.bloodFrenzyUntil) >= now then dmgAmpTaken = dmgAmpTaken + 12 end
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
				if target:getStorageValue(stStorage.ironStanceUntil) >= now then totalReflect = totalReflect + 8 end
				if target:getStorageValue(stStorage.templarCitadelUntil) >= now then totalReflect = totalReflect + 12 end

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
		return string.format("\n[Afinidade Oculta - %s]: %s (%s).", classInfo.name, aff.power, aff.desc)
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
