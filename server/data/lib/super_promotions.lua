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
		templarBastionUntil = 650013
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
			SuperPromotions.giveAscensionSeal(recipient)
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

	if req.action == "choose" then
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

	if inArena or (insideRegion and not killed) then
		-- Desconexao/reconexao durante o duelo conta como derrota
		releaseArenasOwnedBy(player:getGuid())
		player:setStorageValue(st.inArena, -1)
		player:setStorageValue(st.arenaSlot, -1)
		player:setStorageValue(st.trialFailed, -1)
		clearSavedReturnPos(player)
		local tPos = getSafeTemplePos(player)
		player:teleportTo(tPos)
		tPos:sendMagicEffect(CONST_ME_POFF)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "[Prova da Ascensão] Você desconectou durante a luta na arena (considerado derrota). Retorne a Archon Aurelius em Thais (32342, 32269, 6) e peça um novo {crystal} para tentar novamente.")
	elseif insideRegion and killed then
		-- Saiu antes do teleporte automatico de vitoria
		releaseArenasOwnedBy(player:getGuid())
		local dest = getSavedReturnPos(player)
		clearSavedReturnPos(player)
		player:setStorageValue(st.inArena, -1)
		player:setStorageValue(st.arenaSlot, -1)
		player:teleportTo(dest)
		dest:sendMagicEffect(CONST_ME_TELEPORT)
	elseif player:getStorageValue(st.trialFailed) == 1 then
		player:setStorageValue(st.trialFailed, -1)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "[Prova da Ascensão] Você foi derrotado na arena e retornou ao templo. Fale com Archon Aurelius em Thais (32342, 32269, 6) e peça um novo {crystal} para tentar novamente.")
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
	end
end

function SuperPromotions.onStartup()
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
					if sp and sp:isPlayer() and sp:getGuid() ~= info.ownerGuid then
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
end
-- ============================================================================
-- FASE 3: PASSIVAS DE CLASSE & SISTEMA SECRETO DE AFINIDADE OCULTA DE ITENS
-- ============================================================================

SuperPromotions.AFFINITY_COND_ATTR = 900000
SuperPromotions.AFFINITY_COND_HASTE = 900001
SuperPromotions.AFFINITY_COND_REGEN = 900002

SuperPromotions.activeSignatures = SuperPromotions.activeSignatures or {}
SuperPromotions.playerStats = SuperPromotions.playerStats or {}
SuperPromotions.reflectGuard = false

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

-- Tabela modular centralizada de Afinidade Oculta (todos os slots equipaveis).
-- Cada item libera um poder UNICO para 1 ou 2 super classes, sem repetir poderes entre classes.
SuperPromotions.AFFINITY_ITEMS = {
	-- === WANDS & RODS ===
	[30692] = { -- Wand of Destruction
		[11] = {
			power = "Fornalha do Arconte",
			desc = "+3 Magic Level e +5% dano em magias de Fire/Energy",
			stats = { ml = 3, firePct = 5, energyPct = 5 }
		}
	},
	[18409] = { -- Wand of Everblazing
		[11] = {
			power = "Centelha Eterna",
			desc = "+4% Crit Chance e +8% Crit Damage",
			stats = { critChance = 4, critDamage = 8 }
		}
	},
	[18390] = { -- Wand of Defiance
		[12] = {
			power = "Nexo Abissal",
			desc = "+3 Magic Level e +6% dano de Death/Energy",
			stats = { ml = 3, deathPct = 6, energyPct = 6 }
		}
	},
	[8910] = { -- Underworld Rod
		[12] = {
			power = "Sussurro do Vazio",
			desc = "+2 Magic Level e +4% Mana Leech",
			stats = { ml = 2, manaLeech = 4 }
		}
	},
	[30693] = { -- Rod of Destruction (Dual: 13 vs 14)
		[13] = {
			power = "Cetro da Vida",
			desc = "+3 Magic Level e +12% poder de cura",
			stats = { ml = 3, healAmpPct = 12 }
		},
		[14] = {
			power = "Estilhaço Absoluto",
			desc = "+3 Magic Level e +5% Crit Chance (+10% Crit Damage)",
			stats = { ml = 3, critChance = 5, critDamage = 10 }
		}
	},
	[18411] = { -- Muck Rod
		[13] = {
			power = "Raiz Primordial",
			desc = "+2 Magic Level e +6% dano de Earth",
			stats = { ml = 2, earthPct = 6 }
		}
	},
	[18412] = { -- Glacial Rod
		[14] = {
			power = "Cetro Boreal",
			desc = "+3 Magic Level e +7% dano de Ice",
			stats = { ml = 3, icePct = 7 }
		}
	},

	-- === SPELLBOOKS & SHIELDS ===
	[22424] = { -- Umbral Master Spellbook (Dual: 11 vs 13)
		[11] = {
			power = "Grimório das Cinzas",
			desc = "+2 Magic Level e +6% dano de Fire",
			stats = { ml = 2, firePct = 6 }
		},
		[13] = {
			power = "Tomo Silvestre",
			desc = "+300 Max HP e +10% poder de cura",
			stats = { maxHp = 300, healAmpPct = 10 }
		}
	},
	[8918] = { -- Spellbook of Dark Mysteries
		[12] = {
			power = "Códice Umbral",
			desc = "+300 Max Mana e +5% dano de Death",
			stats = { maxMana = 300, deathPct = 5 }
		}
	},
	[12647] = { -- Snake God's Wristguard
		[14] = {
			power = "Guarda Glacial",
			desc = "+2 Magic Level e +8% Crit Damage",
			stats = { ml = 2, critDamage = 8 }
		}
	},
	[15413] = { -- Ornate Shield (Dual: 16 vs 18)
		[16] = {
			power = "Broquel da Ordem",
			desc = "+4 Shielding e -6% dano recebido",
			stats = { shielding = 4, reductionPct = 6 }
		},
		[18] = {
			power = "Muralha Dourada",
			desc = "+5 Shielding e +8% Reflexão Sagrada",
			stats = { shielding = 5, reflectPct = 8 }
		}
	},
	[12644] = { -- Shield of Corruption
		[17] = {
			power = "Escudo Sanguinário",
			desc = "+4 Melee Skills e +4% Life Leech",
			stats = { melee = 4, lifeLeech = 4 }
		}
	},
	[2514] = { -- Mastermind Shield
		[18] = {
			power = "Égide Antiga",
			desc = "+4 Shielding e -6% dano recebido",
			stats = { shielding = 4, reductionPct = 6 }
		}
	},

	-- === ARMAS MELEE ===
	[22403] = { -- Umbral Master Slayer
		[17] = {
			power = "Lâmina do Carniceiro",
			desc = "+4 Sword, +7% Crit Damage e +5% dano em execução",
			stats = { sword = 4, critDamage = 7, executePct = 5 }
		}
	},
	[30684] = { -- Blade of Destruction
		[17] = {
			power = "Gume da Ruína",
			desc = "+3 Sword e +5% Crit Chance (+10% Crit Damage)",
			stats = { sword = 3, critChance = 5, critDamage = 10 }
		}
	},
	[22409] = { -- Umbral Master Chopper
		[17] = {
			power = "Machado Cataclísmico",
			desc = "+4 Axe, +6% Crit Damage e +5% dano em execução",
			stats = { axe = 4, critDamage = 6, executePct = 5 }
		}
	},
	[30686] = { -- Axe of Destruction
		[17] = {
			power = "Fúria Serrilhada",
			desc = "+3 Axe e +5% Crit Chance (+10% Crit Damage)",
			stats = { axe = 3, critChance = 5, critDamage = 10 }
		}
	},
	[22415] = { -- Umbral Master Hammer
		[17] = {
			power = "Martelo Devastador",
			desc = "+4 Club, +7% Crit Damage e +5% dano em execução",
			stats = { club = 4, critDamage = 7, executePct = 5 }
		}
	},
	[30688] = { -- Mace of Destruction
		[17] = {
			power = "Maça da Tempestade",
			desc = "+3 Club e +4% Life Leech",
			stats = { club = 3, lifeLeech = 4 }
		}
	},
	[22400] = { -- Umbral Masterblade
		[18] = {
			power = "Espada do Bastião",
			desc = "+4 Shielding e +350 Max HP",
			stats = { shielding = 4, maxHp = 350 }
		}
	},
	[22406] = { -- Umbral Master Axe
		[18] = {
			power = "Machado Juramentado",
			desc = "+4 Shielding e -5% dano recebido",
			stats = { shielding = 4, reductionPct = 5 }
		}
	},
	[22412] = { -- Umbral Master Mace
		[18] = {
			power = "Maça Consagrada",
			desc = "+4 Shielding e +25 HP regen/s",
			stats = { shielding = 4, hpRegen = 25 }
		}
	},

	-- === ARCOS, BESTAS & MUNICOES ===
	[22418] = { -- Umbral Master Bow
		[15] = {
			power = "Arco do Serafim",
			desc = "+4 Distance e +6% dano Holy extra nos disparos",
			stats = { distance = 4, holyProcPct = 6 }
		}
	},
	[22421] = { -- Umbral Master Crossbow
		[15] = {
			power = "Besta Celestial",
			desc = "+4 Distance e +6% Crit Chance (+12% Crit Damage)",
			stats = { distance = 4, critChance = 6, critDamage = 12 }
		}
	},
	[8854] = { -- Warsinger Bow
		[15] = {
			power = "Canção da Alvorada",
			desc = "+3 Distance e +10% Crit Damage",
			stats = { distance = 3, critDamage = 10 }
		}
	},
	[30690] = { -- Bow of Destruction
		[16] = {
			power = "Arco da Vanguarda",
			desc = "+3 Distance e +4% Life Leech",
			stats = { distance = 3, lifeLeech = 4 }
		}
	},
	[30691] = { -- Crossbow of Destruction
		[16] = {
			power = "Besta da Muralha",
			desc = "+3 Distance e +250 Max HP",
			stats = { distance = 3, maxHp = 250 }
		}
	},
	[29058] = { -- Spectral Bolt
		[15] = {
			power = "Virote Luminoso",
			desc = "+2 Distance e +6% dano Holy extra nos disparos",
			stats = { distance = 2, holyProcPct = 6 }
		}
	},
	[18304] = { -- Crystalline Arrow
		[15] = {
			power = "Flecha Prisma",
			desc = "+3% Crit Chance e +6% Crit Damage",
			stats = { critChance = 3, critDamage = 6 }
		}
	},
	[29057] = { -- Diamond Arrow
		[16] = {
			power = "Munição Consagrada",
			desc = "+2 Distance e +3% Life Leech",
			stats = { distance = 2, lifeLeech = 3 }
		}
	},

	-- === HELMETS ===
	[9778] = { -- Yalahari Mask (Dual: 11 vs 12)
		[11] = {
			power = "Visão Piroclástica",
			desc = "+2 Magic Level e +3% Crit Chance (+8% Crit Damage)",
			stats = { ml = 2, critChance = 3, critDamage = 8 }
		},
		[12] = {
			power = "Coroa do Véu",
			desc = "+3% Mana Leech e -5% dano recebido",
			stats = { manaLeech = 3, reductionPct = 5 }
		}
	},
	[12645] = { -- Elite Draken Helmet
		[15] = {
			power = "Elmo da Mira Divina",
			desc = "+3 Distance e +4% Crit Chance (+8% Crit Damage)",
			stats = { distance = 3, critChance = 4, critDamage = 8 }
		}
	},
	[18403] = { -- Prismatic Helmet
		[16] = {
			power = "Elmo da Guarda",
			desc = "+3 Shielding e +220 Max HP",
			stats = { shielding = 3, maxHp = 220 }
		}
	},
	[2493] = { -- Demon Helmet
		[17] = {
			power = "Elmo da Fúria",
			desc = "+3 Melee Skills e +4% Crit Chance (+8% Crit Damage)",
			stats = { melee = 3, critChance = 4, critDamage = 8 }
		}
	},
	[11302] = { -- Zaoan Helmet
		[18] = {
			power = "Elmo Inexpugnável",
			desc = "+300 Max HP e -5% dano recebido",
			stats = { maxHp = 300, reductionPct = 5 }
		}
	},

	-- === ARMORS ===
	[12643] = { -- Royal Scale Robe (Dual: 11 vs 14)
		[11] = {
			power = "Manto Ígneo",
			desc = "+250 Max Mana e +5% dano de Fire",
			stats = { maxMana = 250, firePct = 5 }
		},
		[14] = {
			power = "Manto da Tundra",
			desc = "+2 Magic Level e +6% dano de Ice",
			stats = { ml = 2, icePct = 6 }
		}
	},
	[9776] = { -- Yalahari Armor
		[12] = {
			power = "Mortalha Etérea",
			desc = "+250 Max HP e -6% dano recebido",
			stats = { maxHp = 250, reductionPct = 6 }
		}
	},
	[18399] = { -- Gill Coat
		[13] = {
			power = "Veste do Bosque",
			desc = "+2 Magic Level e -6% dano recebido",
			stats = { ml = 2, reductionPct = 6 }
		}
	},
	[8888] = { -- Master Archer's Armor
		[15] = {
			power = "Couraça do Arqueiro",
			desc = "+3 Distance e +8% Crit Damage",
			stats = { distance = 3, critDamage = 8 }
		}
	},
	[15407] = { -- Depth Lorica
		[16] = {
			power = "Lorica Inabalável",
			desc = "+3 Distance e -6% dano recebido",
			stats = { distance = 3, reductionPct = 6 }
		}
	},
	[12642] = { -- Royal Draken Mail
		[17] = {
			power = "Armadura Dracônica",
			desc = "+3 Melee Skills e +6% Crit Damage",
			stats = { melee = 3, critDamage = 6 }
		}
	},
	[15406] = { -- Ornate Chestplate
		[18] = {
			power = "Peitoral Imortal",
			desc = "+450 Max HP e -7% dano recebido",
			stats = { maxHp = 450, reductionPct = 7 }
		}
	},

	-- === LEGS ===
	[9777] = { -- Yalahari Leg Piece (Dual: 11 vs 14)
		[11] = {
			power = "Passo Incandescente",
			desc = "+2 Magic Level e +6% Crit Damage",
			stats = { ml = 2, critDamage = 6 }
		},
		[14] = {
			power = "Passo Congelante",
			desc = "+30 Speed e +5% dano de Ice",
			stats = { speed = 30, icePct = 5 }
		}
	},
	[18400] = { -- Gill Legs (Dual: 12 vs 13)
		[12] = {
			power = "Grevas do Éter",
			desc = "+2 Magic Level e +150 Max Mana",
			stats = { ml = 2, maxMana = 150 }
		},
		[13] = {
			power = "Vinhas Protetoras",
			desc = "+200 Max HP e +15 HP regen/s",
			stats = { maxHp = 200, hpRegen = 15 }
		}
	},
	[18405] = { -- Prismatic Legs (Dual: 15 vs 16)
		[15] = {
			power = "Passada Ágil",
			desc = "+2 Distance e +25 Speed",
			stats = { distance = 2, speed = 25 }
		},
		[16] = {
			power = "Grevas da Sentinela",
			desc = "+250 Max HP e +3 Shielding",
			stats = { maxHp = 250, shielding = 3 }
		}
	},
	[15412] = { -- Ornate Legs (Dual: 17 vs 18)
		[17] = {
			power = "Grevas da Investida",
			desc = "+3 Melee Skills e +25 Speed",
			stats = { melee = 3, speed = 25 }
		},
		[18] = {
			power = "Pilares de Aço",
			desc = "+350 Max HP e +3 Shielding",
			stats = { maxHp = 350, shielding = 3 }
		}
	},

	-- === BOOTS ===
	[9932] = { -- Firewalker Boots
		[11] = {
			power = "Rastro Vulcânico",
			desc = "+30 Speed e +4% dano de Fire",
			stats = { speed = 30, firePct = 4 }
		}
	},
	[6132] = { -- Pair of Soft Boots (inativa) - Dual: 12 vs 13
		[12] = {
			power = "Elo Drenante",
			desc = "+25 Mana regen/s e +2% Mana Leech",
			stats = { manaRegen = 25, manaLeech = 2 }
		},
		[13] = {
			power = "Seiva Constante",
			desc = "+20 HP regen/s e +10% poder de cura",
			stats = { hpRegen = 20, healAmpPct = 10 }
		}
	},
	[2195] = { -- Boots of Haste
		[14] = {
			power = "Ventos do Norte",
			desc = "+35 Speed e +3% Crit Chance (+8% Crit Damage)",
			stats = { speed = 35, critChance = 3, critDamage = 8 }
		}
	},
	[18406] = { -- Prismatic Boots
		[15] = {
			power = "Asas de Prata",
			desc = "+30 Speed e +3% Crit Chance (+8% Crit Damage)",
			stats = { speed = 30, critChance = 3, critDamage = 8 }
		}
	},
	[15410] = { -- Depth Calcei (Dual: 16 vs 18)
		[16] = {
			power = "Botas da Fronteira",
			desc = "+200 Max HP e -4% dano recebido",
			stats = { maxHp = 200, reductionPct = 4 }
		},
		[18] = {
			power = "Base Firme",
			desc = "+300 Max HP e -5% dano recebido",
			stats = { maxHp = 300, reductionPct = 5 }
		}
	},
	[11240] = { -- Guardian Boots
		[17] = {
			power = "Passos da Guerra",
			desc = "+2 Melee Skills e +4% Life Leech",
			stats = { melee = 2, lifeLeech = 4 }
		}
	},

	-- === RINGS ===
	[8266] = { -- Koshei's Ancient Amulet (necklace)
		[12] = {
			power = "Amuleto do Ocaso",
			desc = "+2 Magic Level e -5% dano recebido",
			stats = { ml = 2, reductionPct = 5 }
		}
	},
	[2123] = { -- Ring of the Sky
		[13] = {
			power = "Anel da Aurora",
			desc = "+2 Magic Level e +160 Max Mana",
			stats = { ml = 2, maxMana = 160 }
		}
	},
	[29003] = { -- Butterfly Ring
		[14] = {
			power = "Prisma Gélido",
			desc = "+2 Magic Level e +20 Speed",
			stats = { ml = 2, speed = 20 }
		}
	},
	[2169] = { -- Time Ring (inativo)
		[15] = {
			power = "Reflexo Temporal",
			desc = "+2 Distance e +30 Speed",
			stats = { distance = 2, speed = 30 }
		}
	},
	[18408] = { -- Prismatic Ring (inativo) - Dual: 16 vs 18
		[16] = {
			power = "Selo Prismático",
			desc = "+2 Distance e -5% dano recebido",
			stats = { distance = 2, reductionPct = 5 }
		},
		[18] = {
			power = "Anel Inquebrável",
			desc = "+4 Shielding e +6% Reflexão Sagrada",
			stats = { shielding = 4, reflectPct = 6 }
		}
	},

	-- === NECKLACES & AMULETS ===
	[26182] = { -- Collar of Blue Plasma (Dual: 11 vs 15)
		[11] = {
			power = "Fio da Pira",
			desc = "+2 Magic Level e +15 Mana regen/s",
			stats = { ml = 2, manaRegen = 15 }
		},
		[15] = {
			power = "Luz da Sentinela",
			desc = "+2 Distance e +5% dano Holy extra nos disparos",
			stats = { distance = 2, holyProcPct = 5 }
		}
	},
	[26199] = { -- Collar of Green Plasma (inativo)
		[13] = {
			power = "Coração Esmeralda",
			desc = "+250 Max HP e +18 Mana regen/s",
			stats = { maxHp = 250, manaRegen = 18 }
		}
	},
	[18402] = { -- Gill Necklace
		[14] = {
			power = "Colar de Geada",
			desc = "+2 Magic Level e +6% Crit Damage",
			stats = { ml = 2, critDamage = 6 }
		}
	},
	[30800] = { -- Foxtail Amulet (Dual: 16 vs 18)
		[16] = {
			power = "Talismã da Vanguarda",
			desc = "+220 Max HP e +3% Life Leech",
			stats = { maxHp = 220, lifeLeech = 3 }
		},
		[18] = {
			power = "Amuleto do Guardião",
			desc = "+350 Max HP e -5% dano recebido",
			stats = { maxHp = 350, reductionPct = 5 }
		}
	},
	[26184] = { -- Collar of Red Plasma
		[17] = {
			power = "Colar Carmesim",
			desc = "+3 Melee Skills e +5% Crit Chance (+10% Crit Damage)",
			stats = { melee = 3, critChance = 5, critDamage = 10 }
		}
	},

	-- === BACKPACKS ===
	[18394] = { -- Crystal Backpack (Dual: 11 vs 14)
		[11] = {
			power = "Reserva Ígnea",
			desc = "+180 Max Mana e +2% Crit Chance (+6% Crit Damage)",
			stats = { maxMana = 180, critChance = 2, critDamage = 6 }
		},
		[14] = {
			power = "Aljava Criogênica",
			desc = "+200 Max Mana e +25 Speed",
			stats = { maxMana = 200, speed = 25 }
		}
	},
	[10521] = { -- Moon Backpack
		[12] = {
			power = "Bolsa do Eclipse",
			desc = "+220 Max Mana e +2% Mana Leech",
			stats = { maxMana = 220, manaLeech = 2 }
		}
	},
	[2365] = { -- Backpack of Holding (Dual: 13 vs 16)
		[13] = {
			power = "Relicário Vivo",
			desc = "+200 Max Mana e +8% poder de cura",
			stats = { maxMana = 200, healAmpPct = 8 }
		},
		[16] = {
			power = "Fardo Abençoado",
			desc = "+240 Max HP e +2 Distance",
			stats = { maxHp = 240, distance = 2 }
		}
	},
	[10518] = { -- Demon Backpack (Dual: 17 vs 18)
		[17] = {
			power = "Bolsa do Saqueador",
			desc = "+2 Melee Skills e +3% Life Leech",
			stats = { melee = 2, lifeLeech = 3 }
		},
		[18] = {
			power = "Relicário Blindado",
			desc = "+300 Max HP e +3 Shielding",
			stats = { maxHp = 300, shielding = 3 }
		}
	}
}

-- Aliases de itens transformados ao equipar (garante Look e Bonus no item ativo e inativo)
SuperPromotions.AFFINITY_ITEMS[2640] = SuperPromotions.AFFINITY_ITEMS[6132]   -- Soft Boots ativa
SuperPromotions.AFFINITY_ITEMS[2206] = SuperPromotions.AFFINITY_ITEMS[2169]   -- Time Ring ativo
SuperPromotions.AFFINITY_ITEMS[18528] = SuperPromotions.AFFINITY_ITEMS[18408] -- Prismatic Ring ativo
SuperPromotions.AFFINITY_ITEMS[26183] = SuperPromotions.AFFINITY_ITEMS[26199] -- Collar of Green Plasma ativo

local function clearAffinityConditions(player)
	player:removeCondition(CONDITION_ATTRIBUTES, SuperPromotions.AFFINITY_COND_ATTR)
	player:removeCondition(CONDITION_HASTE, SuperPromotions.AFFINITY_COND_HASTE)
	player:removeCondition(CONDITION_REGENERATION, SuperPromotions.AFFINITY_COND_REGEN)
end

local function accumulateStats(acc, s)
	if not s then return end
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
	if s.critChance then acc.critChance = acc.critChance + s.critChance end
	if s.critDamage then acc.critDamage = acc.critDamage + s.critDamage end
	if s.lifeLeech then acc.lifeLeech = acc.lifeLeech + s.lifeLeech end
	if s.manaLeech then acc.manaLeech = acc.manaLeech + s.manaLeech end
	if s.speed then acc.speed = acc.speed + s.speed end
	if s.hpRegen then acc.hpRegen = acc.hpRegen + s.hpRegen end
	if s.manaRegen then acc.manaRegen = acc.manaRegen + s.manaRegen end
	if s.firePct then acc.firePct = acc.firePct + s.firePct end
	if s.energyPct then acc.energyPct = acc.energyPct + s.energyPct end
	if s.deathPct then acc.deathPct = acc.deathPct + s.deathPct end
	if s.earthPct then acc.earthPct = acc.earthPct + s.earthPct end
	if s.icePct then acc.icePct = acc.icePct + s.icePct end
	if s.healAmpPct then acc.healAmpPct = acc.healAmpPct + s.healAmpPct end
	if s.holyProcPct then acc.holyProcPct = acc.holyProcPct + s.holyProcPct end
	if s.reductionPct then acc.reductionPct = acc.reductionPct + s.reductionPct end
	if s.executePct then acc.executePct = acc.executePct + s.executePct end
	if s.reflectPct then acc.reflectPct = acc.reflectPct + s.reflectPct end
	if s.siphonManaPct then acc.siphonManaPct = acc.siphonManaPct + s.siphonManaPct end
end

function SuperPromotions.syncAffinity(player)
	if not player or not player:isPlayer() then
		return
	end
	local pid = player:getId()
	local vocId = player:getVocation():getId()

	if not SuperPromotions.CLASSES[vocId] then
		if SuperPromotions.activeSignatures[pid] then
			clearAffinityConditions(player)
			SuperPromotions.activeSignatures[pid] = nil
			SuperPromotions.playerStats[pid] = nil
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
		return
	end
	SuperPromotions.activeSignatures[pid] = sig

	local acc = {
		ml = 0, sword = 0, axe = 0, club = 0, distance = 0, shielding = 0,
		maxHp = 0, maxMana = 0, critChance = 0, critDamage = 0,
		lifeLeech = 0, manaLeech = 0, speed = 0, hpRegen = 0, manaRegen = 0,
		firePct = 0, energyPct = 0, deathPct = 0, earthPct = 0, icePct = 0,
		healAmpPct = 0, holyProcPct = 0, reductionPct = 0, executePct = 0,
		reflectPct = 0, siphonManaPct = 0
	}

	-- Soma passivas da super classe
	accumulateStats(acc, SuperPromotions.CLASS_PASSIVES[vocId])

	-- Soma afinidades ocultas nos 10 slots equipados
	local seenSlotsItem = {}
	for slot = CONST_SLOT_HEAD, CONST_SLOT_AMMO do
		local item = player:getSlotItem(slot)
		if item then
			local iid = item:getId()
			local entry = SuperPromotions.AFFINITY_ITEMS[iid]
			local aff = entry and entry[vocId]
			if aff and not seenSlotsItem[iid] then
				-- Evita explorar dois slots com o mesmo item (ex: dupla espada)
				seenSlotsItem[iid] = true
				accumulateStats(acc, aff.stats)
			end
		end
	end

	SuperPromotions.playerStats[pid] = acc
	clearAffinityConditions(player)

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

	if acc.speed > 0 then
		local haste = Condition(CONDITION_HASTE, SuperPromotions.AFFINITY_COND_HASTE)
		haste:setParameter(CONDITION_PARAM_TICKS, -1)
		haste:setParameter(CONDITION_PARAM_SPEED, acc.speed * 2)
		player:addCondition(haste, true)
	end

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
end

local function delayedSync(playerId)
	local player = Player(playerId)
	if player then
		SuperPromotions.syncAffinity(player)
	end
end

function SuperPromotions.scheduleSync(playerId)
	if playerId then
		addEvent(delayedSync, 1, playerId)
	end
end

function SuperPromotions.syncAllOnline()
	local players = Game.getPlayers()
	for i = 1, #players do
		local p = players[i]
		if p and SuperPromotions.CLASSES[p:getVocation():getId()] then
			SuperPromotions.syncAffinity(p)
		end
	end
end

function SuperPromotions.onDeath(player)
	if not player or not player:isPlayer() then
		return
	end
	local st = SuperPromotions.config.storages
	if player:getStorageValue(st.inArena) == 1 or isPositionInArenaRegion(player:getPosition()) then
		player:setStorageValue(st.inArena, -1)
		player:setStorageValue(st.arenaSlot, -1)
		if player:getStorageValue(st.sentinelKilled) ~= 1 then
			player:setStorageValue(st.trialFailed, 1)
		end
		clearSavedReturnPos(player)
		releaseArenasOwnedBy(player:getGuid())
	end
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
		if player:getStorageValue(st.sentinelKilled) ~= 1 then
			player:setStorageValue(st.trialFailed, 1)
			player:teleportTo(getSafeTemplePos(player))
		else
			player:teleportTo(getSavedReturnPos(player))
		end
		clearSavedReturnPos(player)
	end
	local pid = player:getId()
	SuperPromotions.activeSignatures[pid] = nil
	SuperPromotions.playerStats[pid] = nil
end

function SuperPromotions.getHealingBonusPct(player)
	if not player then
		return 0
	end
	local pid = player:getId()
	local stats = SuperPromotions.playerStats[pid]
	if not stats and SuperPromotions.isSuperPromoted(player) then
		SuperPromotions.syncAffinity(player)
		stats = SuperPromotions.playerStats[pid]
	end
	return stats and (stats.healAmpPct or 0) or 0
end

function SuperPromotions.onCombatSpell(player, normalDamage, elementDamage, elementType, changeDamage)
	if not player or not SuperPromotions.isSuperPromoted(player) then
		return normalDamage, elementDamage, elementType, changeDamage
	end
	if normalDamage > 0 then
		local healPct = SuperPromotions.getHealingBonusPct(player)
		if healPct > 0 then
			normalDamage = math.floor(normalDamage * (1 + healPct / 100))
		end
	end
	return normalDamage, elementDamage, elementType, changeDamage
end

function SuperPromotions.onDrainHealth(target, attacker, typePrimary, damagePrimary, typeSecondary, damageSecondary, colorPrimary, colorSecondary)
	if not target or not attacker or typePrimary == COMBAT_HEALING then
		return typePrimary, damagePrimary, typeSecondary, damageSecondary, colorPrimary, colorSecondary
	end

	-- 1) Modificadores ofensivos quando o atacante e Super Promovido
	if attacker:isPlayer() and SuperPromotions.isSuperPromoted(attacker) then
		local aid = attacker:getId()
		local stats = SuperPromotions.playerStats[aid]
		if not stats then
			SuperPromotions.syncAffinity(attacker)
			stats = SuperPromotions.playerStats[aid]
		end

		if stats then
			local mult = 1.0
			if typePrimary == COMBAT_FIREDAMAGE and stats.firePct > 0 then
				mult = mult + (stats.firePct / 100)
			elseif typePrimary == COMBAT_ENERGYDAMAGE and stats.energyPct > 0 then
				mult = mult + (stats.energyPct / 100)
			elseif typePrimary == COMBAT_DEATHDAMAGE and stats.deathPct > 0 then
				mult = mult + (stats.deathPct / 100)
			elseif typePrimary == COMBAT_EARTHDAMAGE and stats.earthPct > 0 then
				mult = mult + (stats.earthPct / 100)
			elseif typePrimary == COMBAT_ICEDAMAGE and stats.icePct > 0 then
				mult = mult + (stats.icePct / 100)
			end

			if stats.executePct > 0 and target ~= attacker and target:getHealth() <= math.floor(target:getMaxHealth() * 0.4) then
				mult = mult + (stats.executePct / 100)
			end

			if mult > 1.0 and damagePrimary > 0 then
				damagePrimary = math.floor(damagePrimary * mult)
			end

			if stats.holyProcPct > 0 and target ~= attacker and (typePrimary == COMBAT_PHYSICALDAMAGE) and (typeSecondary == COMBAT_NONE or damageSecondary == 0) then
				local bonusHoly = math.max(1, math.floor(damagePrimary * (stats.holyProcPct / 100)))
				typeSecondary = COMBAT_HOLYDAMAGE
				damageSecondary = bonusHoly
			end

			if stats.siphonManaPct > 0 and target ~= attacker and (typePrimary == COMBAT_DEATHDAMAGE or typePrimary == COMBAT_ENERGYDAMAGE) and damagePrimary > 0 then
				local manaGain = math.max(1, math.floor(damagePrimary * (stats.siphonManaPct / 100)))
				attacker:addMana(manaGain)
			end
		end
	end

	-- 2) Modificadores defensivos e reflexao quando o alvo e jogador Super Promovido
	if target:isPlayer() and SuperPromotions.isSuperPromoted(target) then
		local tid = target:getId()
		local stats = SuperPromotions.playerStats[tid]
		if not stats then
			SuperPromotions.syncAffinity(target)
			stats = SuperPromotions.playerStats[tid]
		end

		local totalReduction = stats and (stats.reductionPct or 0) or 0
		local now = os.time()
		local st = SuperPromotions.config.storages
		if target:getStorageValue(st.voidAegisUntil) >= now then
			totalReduction = totalReduction + 18
		end
		if target:getStorageValue(st.wardenWardUntil) >= now then
			totalReduction = totalReduction + 15
		end
		if target:getStorageValue(st.templarBastionUntil) >= now then
			totalReduction = totalReduction + 20
		end

		if totalReduction > 0 then
			totalReduction = math.min(40, totalReduction)
			local factor = 1 - (totalReduction / 100)
			if damagePrimary > 0 then
				damagePrimary = math.max(1, math.floor(damagePrimary * factor))
			end
			if damageSecondary > 0 then
				damageSecondary = math.max(1, math.floor(damageSecondary * factor))
			end
		end

		if stats and stats.reflectPct > 0 and not SuperPromotions.reflectGuard and attacker ~= target and typePrimary == COMBAT_PHYSICALDAMAGE and damagePrimary > 0 then
			local reflectDmg = math.floor(damagePrimary * (stats.reflectPct / 100))
			local tPos = target:getPosition()
			local aPos = attacker:getPosition()
			if reflectDmg > 0 and tPos.z == aPos.z and tPos:getDistance(aPos) <= 2 then
				SuperPromotions.reflectGuard = true
				pcall(doTargetCombatHealth, target:getId(), attacker, COMBAT_HOLYDAMAGE, -reflectDmg, -reflectDmg, CONST_ME_HOLYDAMAGE)
				SuperPromotions.reflectGuard = false
			end
		end
	end

	return typePrimary, damagePrimary, typeSecondary, damageSecondary, colorPrimary, colorSecondary
end

function SuperPromotions.getLookAffinityText(viewer, item)
	if not viewer or not item or not SuperPromotions.isSuperPromoted(viewer) then
		return nil
	end
	local entry = SuperPromotions.AFFINITY_ITEMS[item:getId()]
	if not entry then
		return nil
	end
	local vocId = viewer:getVocation():getId()
	local aff = entry[vocId]
	if aff then
		local classInfo = SuperPromotions.CLASSES[vocId]
		return string.format("\n[Afinidade Oculta - %s]: %s (%s).", classInfo.name, aff.power, aff.desc)
	end
	return "\n[Afinidade Oculta]: Este item sela uma ressonância destinada a outra Ascensão."
end

local RESET_STORAGE_KEYS = {
	650000, 650001, 650002, 650003, 650004, 650005,
	650011, 650012, 650013, 650014, 650015, 650016,
	650017, 650018, 650019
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

		if SuperPromotions.syncAffinity then
			SuperPromotions.syncAffinity(target)
		end
		if SuperPromotions.syncClientVocation then
			SuperPromotions.syncClientVocation(target)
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
