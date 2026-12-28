-- Sistema de Quest de Despertar Tier 2 - Despertar Primordial (Level 550+ / Poderes Ocultos 300-400)
-- Depende de SuperPromotions (carregado logo apos data/lib/super_promotions.lua)

SuperPromotions.TIER2_ARENA_CONFIG = {
	originX = 28100,
	originY = 29600,
	z = 7,
	spacing = 60,
	cols = 10,
	maxRadius = 10,
	durationSec = 420
}

SuperPromotions.TIER2_TRIALS = {
	[5] = {
		bossName = "Eco Primordial de Pyre",
		arenaName = "Santuário Primordial da Forja Arcana",
		radius = 8,
		ground = 407,
		accentGround = 406,
		wallH = 1025,
		wallV = 1026,
		pillarItem = 1515,
		pillars = { {-4, -4}, {4, -4}, {-4, 4}, {4, 4} }
	},
	[6] = {
		bossName = "Eco Primordial de Sylvan",
		arenaName = "Santuário Primordial do Ciclo Eterno",
		radius = 8,
		ground = 406,
		accentGround = 106,
		wallH = 1052,
		wallV = 1051,
		pillarItem = 1515,
		pillars = { {-4, -4}, {4, -4}, {-4, 4}, {4, 4} }
	},
	[7] = {
		bossName = "Eco Primordial de Valkor",
		arenaName = "Santuário Primordial da Vigília Astral",
		radius = 8,
		ground = 406,
		accentGround = 407,
		wallH = 1044,
		wallV = 1045,
		pillarItem = 1515,
		pillars = { {-4, -4}, {4, -4}, {-4, 4}, {4, 4} }
	},
	[8] = {
		bossName = "Eco Primordial de Ferron",
		arenaName = "Santuário Primordial do Bastião de Sangue",
		radius = 8,
		ground = 407,
		accentGround = 416,
		wallH = 1025,
		wallV = 1026,
		pillarItem = 1515,
		pillars = { {-5, -5}, {5, -5}, {-5, 5}, {5, 5} }
	},
	[21] = {
		bossName = "Eco Primordial de Kailor",
		arenaName = "Santuário Primordial do Lótus Eterno",
		radius = 8,
		ground = 406,
		accentGround = 424,
		wallH = 1025,
		wallV = 1026,
		pillarItem = 1515,
		pillars = { {-4, -4}, {4, -4}, {-4, 4}, {4, 4} }
	}
}

SuperPromotions.TIER2_BOSS_NAMES = {
	["eco primordial de pyre"] = true,
	["eco primordial de sylvan"] = true,
	["eco primordial de valkor"] = true,
	["eco primordial de ferron"] = true,
	["eco primordial de kailor"] = true
}

SuperPromotions.TIER2_SUMMON_NAME = "Primordial Resonance"

-- Criaturas de áreas endgame 300+ validadas no mapa atual
SuperPromotions.TIER2_TRIAL_MONSTERS = {
	["falcon knight"] = true,
	["falcon paladin"] = true,
	["cobra assassin"] = true,
	["cobra scout"] = true,
	["cobra vizier"] = true,
	["naga archer"] = true,
	["naga warrior"] = true,
	["makara"] = true,
	["foam stalker"] = true,
	["cloak of terror"] = true,
	["vibrant phantom"] = true,
	["courage leech"] = true,
	["bony sea devil"] = true,
	["capricious phantom"] = true,
	["turbulent elemental"] = true,
	["brachiodemon"] = true,
	["infernal demon"] = true,
	["infernal phantom"] = true,
	["branchy crawler"] = true,
	["mould phantom"] = true,
	["rotten golem"] = true,
	["many faces"] = true,
	["distorted phantom"] = true,
	["mirror image"] = true,
	["emerald tortoise"] = true,
	["gore horn"] = true,
	["gorerilla"] = true,
	["headpecker"] = true,
	["hulking prehemoth"] = true,
	["mantosaurus"] = true,
	["mercurial menace"] = true,
	["nighthunter"] = true,
	["noxious ripptor"] = true,
	["sabretooth"] = true,
	["shrieking cry-stal"] = true,
	["stalking stalk"] = true,
	["sulphider"] = true,
	["sulphur spouter"] = true,
	["undertaker"] = true,
	["darklight construct"] = true,
	["darklight emitter"] = true,
	["darklight matter"] = true,
	["darklight source"] = true,
	["darklight striker"] = true,
	["bloated man-maggot"] = true,
	["rotten man-maggot"] = true,
	["oozing carcass"] = true,
	["oozing corpus"] = true,
	["sopping carcass"] = true,
	["sopping corpus"] = true,
	["walking pillar"] = true,
	["wandering pillar"] = true,
	["meandering mushroom"] = true,
	["mycobiontic beetle"] = true,
	["converter"] = true
}

SuperPromotions.activeTier2Arenas = SuperPromotions.activeTier2Arenas or {}
SuperPromotions.activeTier2Bosses = SuperPromotions.activeTier2Bosses or {}

local function getTier2SlotOrigin(slotIdx)
	local cfg = SuperPromotions.TIER2_ARENA_CONFIG
	local idx0 = slotIdx - 1
	local col = idx0 % cfg.cols
	local row = math.floor(idx0 / cfg.cols)
	return Position(cfg.originX + col * cfg.spacing, cfg.originY + row * cfg.spacing, cfg.z)
end

local function getTier2SlotFromPos(pos)
	if not pos then
		return nil
	end
	local cfg = SuperPromotions.TIER2_ARENA_CONFIG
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
	if col < 0 or col >= cfg.cols or row < 0 or row > 12 then
		return nil
	end
	local cx = cfg.originX + col * cfg.spacing
	local cy = cfg.originY + row * cfg.spacing
	if math.abs(pos.x - cx) <= cfg.maxRadius and math.abs(pos.y - cy) <= cfg.maxRadius then
		return row * cfg.cols + col + 1
	end
	return nil
end

function SuperPromotions.isPositionInTier2ArenaRegion(pos)
	return getTier2SlotFromPos(pos) ~= nil
end

local function getTier2SavedReturnPos(player)
	local st = SuperPromotions.config.storages
	local rx = player:getStorageValue(st.tier2ReturnX)
	local ry = player:getStorageValue(st.tier2ReturnY)
	local rz = player:getStorageValue(st.tier2ReturnZ)
	if rx > 0 and ry > 0 and rz >= 0 then
		local p = Position(rx, ry, rz)
		if not SuperPromotions.isPositionInTier2ArenaRegion(p) and Tile(p) then
			return p
		end
	end
	return SuperPromotions.config.npcPos
end

local function clearTier2SavedReturnPos(player)
	local st = SuperPromotions.config.storages
	player:setStorageValue(st.tier2ReturnX, -1)
	player:setStorageValue(st.tier2ReturnY, -1)
	player:setStorageValue(st.tier2ReturnZ, -1)
end

local function cleanTier2ArenaSlotContents(slotIdx)
	local origin = getTier2SlotOrigin(slotIdx)
	local maxR = SuperPromotions.TIER2_ARENA_CONFIG.maxRadius
	local specs = Game.getSpectators(origin, false, false, maxR, maxR, maxR, maxR)
	if specs then
		for i = 1, #specs do
			local c = specs[i]
			if c and not c:isPlayer() then
				if c:isMonster() then
					SuperPromotions.activeTier2Bosses[c:getId()] = nil
				end
				c:remove()
			end
		end
	end
	for dx = -maxR, maxR do
		for dy = -maxR, maxR do
			local tile = Tile(Position(origin.x + dx, origin.y + dy, origin.z))
			if tile then
				local ground = tile:getGround()
				local count = tile:getThingCount()
				for idx = count - 1, 0, -1 do
					local thing = tile:getThing(idx)
					if thing and thing:isItem() and (not ground or thing:getUniqueId() ~= ground:getUniqueId()) then
						thing:remove()
					end
				end
			end
		end
	end
end

local function releaseTier2ArenaSlot(slotIdx)
	local info = SuperPromotions.activeTier2Arenas[slotIdx]
	if info then
		if info.bossId then
			local b = Monster(info.bossId)
			if b then
				b:getPosition():sendMagicEffect(CONST_ME_POFF)
				b:remove()
			end
			SuperPromotions.activeTier2Bosses[info.bossId] = nil
		end
		if info.addIds then
			for i = 1, #info.addIds do
				local m = Monster(info.addIds[i])
				if m then
					m:getPosition():sendMagicEffect(CONST_ME_POFF)
					m:remove()
				end
			end
		end
		SuperPromotions.activeTier2Arenas[slotIdx] = nil
	end
	cleanTier2ArenaSlotContents(slotIdx)
end

function SuperPromotions.releaseTier2ArenasOwnedBy(ownerGuid)
	if not ownerGuid then
		return
	end
	for slotIdx, info in pairs(SuperPromotions.activeTier2Arenas) do
		if info.ownerGuid == ownerGuid then
			releaseTier2ArenaSlot(slotIdx)
		end
	end
end

local function allocateTier2ArenaSlot()
	for slotIdx = 1, 100 do
		local info = SuperPromotions.activeTier2Arenas[slotIdx]
		if not info then
			local origin = getTier2SlotOrigin(slotIdx)
			local maxR = SuperPromotions.TIER2_ARENA_CONFIG.maxRadius
			local specs = Game.getSpectators(origin, false, true, maxR, maxR, maxR, maxR)
			if not specs or #specs == 0 then
				return slotIdx
			end
		end
	end
	return nil
end

local function buildTier2ArenaSlot(slotIdx, parentVocId)
	local trial = SuperPromotions.TIER2_TRIALS[parentVocId]
	if not trial then
		return nil
	end
	local origin = getTier2SlotOrigin(slotIdx)
	local maxR = SuperPromotions.TIER2_ARENA_CONFIG.maxRadius
	local r = trial.radius

	cleanTier2ArenaSlotContents(slotIdx)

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

	local cornerOff = r - 1
	for _, cOff in ipairs({ {-cornerOff, -cornerOff}, {cornerOff, -cornerOff}, {-cornerOff, cornerOff}, {cornerOff, cornerOff} }) do
		local cTile = Tile(Position(origin.x + cOff[1], origin.y + cOff[2], origin.z))
		if cTile then
			cTile:addItem(1484, 1, FLAG_NOLIMIT)
		end
	end

	for _, pOff in ipairs(trial.pillars) do
		local pTile = Tile(Position(origin.x + pOff[1], origin.y + pOff[2], origin.z))
		if pTile then
			pTile:addItem(trial.pillarItem, 1, FLAG_NOLIMIT)
		end
	end

	return origin, trial
end

function SuperPromotions.giveTier2Catalyst(player)
	if SuperPromotions.findQuestItem(player, SuperPromotions.config.tier2CatalystItemId, SuperPromotions.config.tier2CatalystActionId) then
		return true
	end
	return SuperPromotions.deliverQuestItem(
		player,
		SuperPromotions.config.tier2CatalystItemId,
		SuperPromotions.config.tier2CatalystActionId,
		"Catalisador Primordial",
		"Um catalisador sintonizado às relíquias Lv. 300-400. Use-o (sem PZ Lock) para abrir seu Santuário Primordial instanciado e enfrentar o Eco Primordial da sua linhagem."
	)
end

function SuperPromotions.giveTier2Core(player)
	if SuperPromotions.findQuestItem(player, SuperPromotions.config.tier2CoreItemId, SuperPromotions.config.tier2CoreActionId) then
		return true
	end
	return SuperPromotions.deliverQuestItem(
		player,
		SuperPromotions.config.tier2CoreItemId,
		SuperPromotions.config.tier2CoreActionId,
		"Núcleo Primordial Desperto",
		"Extraído do Eco Primordial derrotado. Entregue a Archon Aurelius em Thais (32342, 32269, 6) ou use próximo a ele para selar o Despertar Primordial."
	)
end

local function triggerPhase2IfNeeded(slotIdx, info)
	if not info or info.phase2Triggered or not info.bossId then
		return
	end
	local boss = Monster(info.bossId)
	if not boss or boss:getHealth() <= 0 then
		return
	end
	if boss:getHealth() > math.floor(boss:getMaxHealth() * 0.50) then
		return
	end

	info.phase2Triggered = true
	local origin = getTier2SlotOrigin(slotIdx)
	info.addIds = {}
	for _, off in ipairs({ {-3, 0}, {3, 0} }) do
		local sPos = Position(origin.x + off[1], origin.y + off[2], origin.z)
		local add = Game.createMonster(SuperPromotions.TIER2_SUMMON_NAME, sPos, true, false)
		if add then
			info.addIds[#info.addIds + 1] = add:getId()
			sPos:sendMagicEffect(CONST_ME_ENERGYAREA)
		end
	end
	boss:getPosition():sendMagicEffect(CONST_ME_FIREAREA)

	for _, online in ipairs(Game.getPlayers()) do
		if online:getGuid() == info.ownerGuid then
			online:sendTextMessage(MESSAGE_EVENT_ADVANCE,
				"[Santuário Primordial - Fase 2] O Eco Primordial entrou em sobrecarga e manifestou duas Ressonâncias Primordiais!")
			break
		end
	end
end

local function monitorTier2BossPhase(slotIdx, bossCid)
	local info = SuperPromotions.activeTier2Arenas[slotIdx]
	if not info or info.bossId ~= bossCid or info.phase2Triggered then
		return
	end
	triggerPhase2IfNeeded(slotIdx, info)
	if not info.phase2Triggered then
		addEvent(monitorTier2BossPhase, 1200, slotIdx, bossCid)
	end
end

local function handleTier2ArenaTimeout(slotIdx)
	local info = SuperPromotions.activeTier2Arenas[slotIdx]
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
	releaseTier2ArenaSlot(slotIdx)
	if owner then
		local st = SuperPromotions.config.storages
		owner:setStorageValue(st.tier2InArena, -1)
		owner:setStorageValue(st.tier2ArenaSlot, -1)
		owner:setStorageValue(st.tier2TrialFailed, -1)
		clearTier2SavedReturnPos(owner)
		if SuperPromotions.isArenaStaff(owner) then
			owner:sendTextMessage(MESSAGE_EVENT_ADVANCE, "[Despertar Primordial - Staff] O tempo desta instância expirou; como Staff, você permanece na arena.")
			return
		end
		local tPos = SuperPromotions.getSafeTemplePos(owner)
		owner:teleportTo(tPos)
		tPos:sendMagicEffect(CONST_ME_POFF)
		owner:sendTextMessage(MESSAGE_EVENT_ADVANCE, "[Santuário Primordial] Tempo esgotado (derrota)! Você foi enviado ao templo e precisará solicitar um novo Catalisador Primordial a Archon Aurelius.")
	end
end

local function teleportTier2PlayerAfterVictory(pid, slotIdx)
	local player = Player(pid)
	if player then
		local st = SuperPromotions.config.storages
		local dest = getTier2SavedReturnPos(player)
		clearTier2SavedReturnPos(player)
		player:setStorageValue(st.tier2InArena, -1)
		player:setStorageValue(st.tier2ArenaSlot, -1)
		if not SuperPromotions.isArenaStaff(player) then
			player:teleportTo(dest)
			dest:sendMagicEffect(CONST_ME_TELEPORT)
		end
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE,
			"[Despertar Primordial] Você conquistou o Núcleo Primordial! Fale {primordial} com Archon Aurelius em Thais (32342, 32269, 6) ou use o Núcleo próximo a ele para selar o despertar!")
	end
	if slotIdx then
		releaseTier2ArenaSlot(slotIdx)
	end
end

function SuperPromotions.completeTier2Awakening(player)
	if not player or not player:isPlayer() then
		return false
	end
	local st = SuperPromotions.config.storages
	if not SuperPromotions.isSuperPromoted(player) then
		player:sendCancelMessage("Apenas personagens em uma Super Classe podem selar o Despertar Primordial.")
		return false
	end
	local reqLvl = SuperPromotions.config.tier2RequiredLevel or 550
	if player:getLevel() < reqLvl then
		player:sendCancelMessage("É necessário Nível " .. reqLvl .. "+ para suportar a essência do Despertar Primordial.")
		return false
	end
	if player:getStorageValue(st.tier2Unlocked) == 1 then
		player:sendCancelMessage("Você já concluiu o Despertar Primordial.")
		return false
	end
	if player:getStorageValue(st.tier2BossKilled) ~= 1 and player:getStorageValue(st.tier2Stage) ~= 3 then
		player:sendCancelMessage("Vença primeiro o Eco Primordial da sua linhagem no Santuário Primordial.")
		return false
	end

	local core = SuperPromotions.findQuestItem(player, SuperPromotions.config.tier2CoreItemId, SuperPromotions.config.tier2CoreActionId)
	if core then
		core:remove(1)
	end
	local catalyst = SuperPromotions.findQuestItem(player, SuperPromotions.config.tier2CatalystItemId, SuperPromotions.config.tier2CatalystActionId)
	if catalyst then
		catalyst:remove(1)
	end

	player:setStorageValue(st.tier2Unlocked, 1)
	player:setStorageValue(st.tier2Stage, 4)
	player:setStorageValue(st.tier2BossKilled, 1)
	player:setStorageValue(st.tier2TrialFailed, -1)

	if player.addAchievement then
		player:addAchievement("Primordial Awakener")
	end

	local pPos = player:getPosition()
	pPos:sendMagicEffect(CONST_ME_FIREWORK_YELLOW)
	pPos:sendMagicEffect(CONST_ME_HOLYAREA)

	SuperPromotions.activeSignatures[player:getId()] = nil
	if SuperPromotions.syncAffinity then
		SuperPromotions.syncAffinity(player, true)
	end
	SuperPromotions.sanitizePlayerQuestItems(player)

	player:sendTextMessage(MESSAGE_EVENT_ADVANCE,
		"DESPERTAR PRIMORDIAL CONCLUÍDO! Seu espírito transcendeu o limite arcano e despertou os Poderes Ocultos (Tier 2) de todas as relíquias Nível 300 a 400 (Falcon, Eldritch, Naga, Soul War e Primal) compatíveis com sua Super Classe!")
	player:save()
	return true
end

function SuperPromotions.onUseTier2Catalyst(player, item)
	if not player or not item or item:getActionId() ~= SuperPromotions.config.tier2CatalystActionId then
		return false
	end
	if not SuperPromotions.isQuestItemOwnedBy(player, item) then
		player:sendCancelMessage("Este Catalisador Primordial está vinculado a outro personagem.")
		return true
	end
	local st = SuperPromotions.config.storages
	if not SuperPromotions.isSuperPromoted(player) then
		player:sendCancelMessage("Apenas Super Classes podem sintonizar este Catalisador Primordial.")
		return true
	end
	local reqLvl = SuperPromotions.config.tier2RequiredLevel or 550
	if player:getLevel() < reqLvl then
		player:sendCancelMessage("Você precisa de Nível " .. reqLvl .. "+ para abrir o Santuário Primordial.")
		return true
	end
	if player:getStorageValue(st.tier2Unlocked) == 1 then
		player:sendCancelMessage("Você já concluiu o Despertar Primordial.")
		return true
	end
	if player:getStorageValue(st.tier2BossKilled) == 1 then
		player:sendCancelMessage("Você já derrotou o Eco Primordial. Fale {primordial} com Archon Aurelius em Thais para concluir o Despertar Primordial!")
		return true
	end
	if player:getStorageValue(st.tier2Kills) < (SuperPromotions.config.tier2RequiredKills or 30) then
		player:sendCancelMessage("Complete primeiro os " .. (SuperPromotions.config.tier2RequiredKills or 30) .. " abates da Sintonização Primordial.")
		return true
	end
	if player:getStorageValue(st.tier2InArena) == 1 or SuperPromotions.isPositionInTier2ArenaRegion(player:getPosition()) then
		player:sendCancelMessage("Você já está dentro do Santuário Primordial!")
		return true
	end
	if player:isPzLocked() then
		player:sendCancelMessage("Aguarde seu PZ Lock encerrar antes de ativar o Catalisador Primordial.")
		return true
	end

	local now = os.time()
	local lastSummon = player:getStorageValue(st.tier2Cooldown)
	local cdSec = SuperPromotions.config.tier2SummonCooldownSec or 60
	if lastSummon > 0 and (now - lastSummon) < cdSec then
		player:sendCancelMessage("Aguarde " .. (cdSec - (now - lastSummon)) .. "s para sintonizar um novo Santuário Primordial.")
		return true
	end

	local vocId = player:getVocation():getId()
	local classInfo = SuperPromotions.getClassInfo(vocId)
	local parentVocId = classInfo and classInfo.parentVocId
	local trial = parentVocId and SuperPromotions.TIER2_TRIALS[parentVocId]
	if not trial then
		player:sendCancelMessage("Não foi possível identificar o Santuário Primordial da sua linhagem.")
		return true
	end

	local guid = player:getGuid()
	SuperPromotions.releaseTier2ArenasOwnedBy(guid)

	local slotIdx = allocateTier2ArenaSlot()
	if not slotIdx then
		player:sendCancelMessage("Todos os santuários primordiais estão ocupados no momento. Tente novamente em instantes.")
		return true
	end

	local origin = buildTier2ArenaSlot(slotIdx, parentVocId)
	if not origin then
		releaseTier2ArenaSlot(slotIdx)
		player:sendCancelMessage("Não foi possível preparar seu Santuário Primordial instanciado.")
		return true
	end

	local playerSpawn = Position(origin.x, origin.y + math.max(3, trial.radius - 2), origin.z)
	local bossSpawn = Position(origin.x, origin.y - math.max(3, trial.radius - 3), origin.z)
	local boss = Game.createMonster(trial.bossName, bossSpawn, true, false)
	if not boss then
		releaseTier2ArenaSlot(slotIdx)
		player:sendCancelMessage("Falha ao invocar o guardião primordial (" .. trial.bossName .. ").")
		return true
	end

	local retPos = player:getPosition()
	player:setStorageValue(st.tier2ReturnX, retPos.x)
	player:setStorageValue(st.tier2ReturnY, retPos.y)
	player:setStorageValue(st.tier2ReturnZ, retPos.z)
	player:setStorageValue(st.tier2InArena, 1)
	player:setStorageValue(st.tier2ArenaSlot, slotIdx)
	player:setStorageValue(st.tier2TrialFailed, -1)
	player:setStorageValue(st.tier2Cooldown, now)
	item:remove(1)

	local durSec = SuperPromotions.TIER2_ARENA_CONFIG.durationSec or 420
	SuperPromotions.activeTier2Arenas[slotIdx] = {
		ownerGuid = guid,
		bossId = boss:getId(),
		bossName = trial.bossName,
		phase2Triggered = false,
		addIds = {},
		deadline = now + durSec
	}
	SuperPromotions.activeTier2Bosses[boss:getId()] = {
		ownerGuid = guid,
		slotIdx = slotIdx
	}

	playerSpawn:sendMagicEffect(CONST_ME_TELEPORT)
	bossSpawn:sendMagicEffect(CONST_ME_FIREAREA)
	player:teleportTo(playerSpawn)
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format(
		"[%s] Você entrou no Santuário Primordial solo contra %s! Derrote-o em até %d minutos (morrer ou desconectar conta como derrota).",
		trial.arenaName, trial.bossName, math.floor(durSec / 60)
	))
	addEvent(monitorTier2BossPhase, 1200, slotIdx, boss:getId())
	return true
end

function SuperPromotions.onUseTier2Core(player, item)
	if not player or not item or item:getActionId() ~= SuperPromotions.config.tier2CoreActionId then
		return false
	end
	if not SuperPromotions.isQuestItemOwnedBy(player, item) then
		player:sendCancelMessage("Este Núcleo Primordial está vinculado a outro personagem.")
		return true
	end
	local pos = player:getPosition()
	local npcPos = SuperPromotions.config.npcPos
	if not pos or pos.z ~= npcPos.z or pos:getDistance(npcPos) > 6 then
		player:sendCancelMessage("Leve o Núcleo Primordial até Archon Aurelius em Thais (32342, 32269, 6) e fale {primordial} ou use-o próximo a ele.")
		return true
	end
	SuperPromotions.completeTier2Awakening(player)
	return true
end

function SuperPromotions.onTier2Kill(player, target)
	if not player or not player:isPlayer() or not target or not target:isMonster() then
		return false
	end
	local st = SuperPromotions.config.storages
	local tName = target:getName():lower()

	if SuperPromotions.TIER2_BOSS_NAMES[tName] then
		local bossId = target:getId()
		local meta = SuperPromotions.activeTier2Bosses[bossId]
		SuperPromotions.activeTier2Bosses[bossId] = nil

		local ownerGuid = meta and meta.ownerGuid or nil
		local slotIdx = meta and meta.slotIdx or getTier2SlotFromPos(target:getPosition())
		local recipient = player
		if ownerGuid and player:getGuid() ~= ownerGuid then
			recipient = nil
			for _, online in ipairs(Game.getPlayers()) do
				if online:getGuid() == ownerGuid then
					recipient = online
					break
				end
			end
		end

		local info = slotIdx and SuperPromotions.activeTier2Arenas[slotIdx]
		if info and info.addIds then
			for i = 1, #info.addIds do
				local add = Monster(info.addIds[i])
				if add then
					add:getPosition():sendMagicEffect(CONST_ME_POFF)
					add:remove()
				end
			end
			info.addIds = {}
		end

		if recipient and SuperPromotions.isSuperPromoted(recipient) then
			recipient:setStorageValue(st.tier2BossKilled, 1)
			recipient:setStorageValue(st.tier2Stage, 3)
			recipient:setStorageValue(st.tier2TrialFailed, -1)
			local cat = SuperPromotions.findQuestItem(recipient, SuperPromotions.config.tier2CatalystItemId, SuperPromotions.config.tier2CatalystActionId)
			if cat then
				cat:remove(1)
			end
			local reqKills = SuperPromotions.config.tier2RequiredKills or 30
			if recipient:getStorageValue(st.tier2Kills) < reqKills then
				recipient:setStorageValue(st.tier2Kills, reqKills)
			end
			SuperPromotions.giveTier2Core(recipient)
			recipient:getPosition():sendMagicEffect(CONST_ME_FIREWORK_YELLOW)
			recipient:sendTextMessage(MESSAGE_EVENT_ADVANCE,
				"[Santuário Primordial] Vitória épica! Você extraiu o Núcleo Primordial Desperto e retornará em 2 segundos!")
			addEvent(teleportTier2PlayerAfterVictory, 2500, recipient:getId(), slotIdx)
		elseif slotIdx then
			releaseTier2ArenaSlot(slotIdx)
		end
		return true
	end

	if SuperPromotions.isSuperPromoted(player)
		and player:getLevel() >= (SuperPromotions.config.tier2RequiredLevel or 550)
		and player:getStorageValue(st.tier2Stage) == 1
		and SuperPromotions.TIER2_TRIAL_MONSTERS[tName] then
		local reqKills = SuperPromotions.config.tier2RequiredKills or 30
		local kills = math.max(0, player:getStorageValue(st.tier2Kills))
		if kills < reqKills then
			kills = kills + 1
			player:setStorageValue(st.tier2Kills, kills)
			if kills >= reqKills then
				player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format(
					"[Despertar Primordial] Sintonização Primordial %d/%d concluída! Retorne a Archon Aurelius em Thais (32342, 32269, 6) e diga {primordial} para receber o Catalisador Primordial!",
					kills, reqKills
				))
				player:getPosition():sendMagicEffect(CONST_ME_MAGIC_BLUE)
			else
				player:sendTextMessage(MESSAGE_STATUS_CONSOLE_ORANGE, string.format(
					"[Despertar Primordial] Sintonização Primordial: %d/%d criaturas 300-400 abatidas.", kills, reqKills
				))
			end
		end
	end
	return false
end

function SuperPromotions.onTier2Death(player)
	if not player then
		return
	end
	local st = SuperPromotions.config.storages
	if player:getStorageValue(st.tier2InArena) == 1 or SuperPromotions.isPositionInTier2ArenaRegion(player:getPosition()) then
		player:setStorageValue(st.tier2InArena, -1)
		player:setStorageValue(st.tier2ArenaSlot, -1)
		if not SuperPromotions.isArenaStaff(player) and player:getStorageValue(st.tier2BossKilled) ~= 1 then
			player:setStorageValue(st.tier2TrialFailed, 1)
		end
		clearTier2SavedReturnPos(player)
		SuperPromotions.releaseTier2ArenasOwnedBy(player:getGuid())
	end
end

function SuperPromotions.onTier2Logout(player)
	if not player then
		return
	end
	local st = SuperPromotions.config.storages
	local inside = player:getStorageValue(st.tier2InArena) == 1 or SuperPromotions.isPositionInTier2ArenaRegion(player:getPosition())
	if inside then
		SuperPromotions.releaseTier2ArenasOwnedBy(player:getGuid())
		player:setStorageValue(st.tier2InArena, -1)
		player:setStorageValue(st.tier2ArenaSlot, -1)
		if not SuperPromotions.isArenaStaff(player) then
			if player:getStorageValue(st.tier2BossKilled) ~= 1 then
				player:setStorageValue(st.tier2TrialFailed, 1)
				player:teleportTo(SuperPromotions.getSafeTemplePos(player))
			else
				player:teleportTo(getTier2SavedReturnPos(player))
			end
		end
		clearTier2SavedReturnPos(player)
	end
end

function SuperPromotions.onTier2Login(player)
	if not player or not player:isPlayer() then
		return
	end
	local st = SuperPromotions.config.storages
	local inArena = player:getStorageValue(st.tier2InArena) == 1
	local insideRegion = SuperPromotions.isPositionInTier2ArenaRegion(player:getPosition())
	local killed = player:getStorageValue(st.tier2BossKilled) == 1
	local isStaff = SuperPromotions.isArenaStaff(player)

	if inArena or (insideRegion and not killed) then
		SuperPromotions.releaseTier2ArenasOwnedBy(player:getGuid())
		player:setStorageValue(st.tier2InArena, -1)
		player:setStorageValue(st.tier2ArenaSlot, -1)
		player:setStorageValue(st.tier2TrialFailed, -1)
		clearTier2SavedReturnPos(player)
		if not isStaff then
			local tPos = SuperPromotions.getSafeTemplePos(player)
			player:teleportTo(tPos)
			tPos:sendMagicEffect(CONST_ME_POFF)
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE,
				"[Santuário Primordial] Você desconectou durante o duelo (considerado derrota). Fale {primordial} com Archon Aurelius em Thais para obter um novo Catalisador Primordial.")
		end
	elseif insideRegion and killed then
		SuperPromotions.releaseTier2ArenasOwnedBy(player:getGuid())
		local dest = getTier2SavedReturnPos(player)
		clearTier2SavedReturnPos(player)
		player:setStorageValue(st.tier2InArena, -1)
		player:setStorageValue(st.tier2ArenaSlot, -1)
		if not isStaff then
			player:teleportTo(dest)
			dest:sendMagicEffect(CONST_ME_TELEPORT)
		end
	elseif player:getStorageValue(st.tier2TrialFailed) == 1 then
		player:setStorageValue(st.tier2TrialFailed, -1)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE,
			"[Santuário Primordial] Você foi derrotado na provação do Despertar Primordial. Fale {primordial} com Archon Aurelius em Thais (32342, 32269, 6) para solicitar um novo Catalisador.")
	end

	if player.addAchievement and player:getStorageValue(st.tier2Unlocked) == 1 then
		player:addAchievement("Primordial Awakener")
	end
end

function SuperPromotions.onTier2Tick()
	local now = os.time()
	for slotIdx, info in pairs(SuperPromotions.activeTier2Arenas) do
		if info.deadline and now >= info.deadline then
			handleTier2ArenaTimeout(slotIdx)
		else
			triggerPhase2IfNeeded(slotIdx, info)
			local origin = getTier2SlotOrigin(slotIdx)
			local maxR = SuperPromotions.TIER2_ARENA_CONFIG.maxRadius
			local specs = Game.getSpectators(origin, false, true, maxR, maxR, maxR, maxR)
			if specs then
				for i = 1, #specs do
					local sp = specs[i]
					if sp and sp:isPlayer() and sp:getGuid() ~= info.ownerGuid and not SuperPromotions.isArenaStaff(sp) then
						local tPos = SuperPromotions.getSafeTemplePos(sp)
						sp:teleportTo(tPos)
						sp:sendCancelMessage("Este Santuário Primordial pertence a outro jogador.")
					end
				end
			end
		end
	end
end
