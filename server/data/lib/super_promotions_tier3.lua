-- Sistema de Quest de Despertar Tier 3 - Despertar Astral (Level 700+ / Poderes Ocultos 401+)
-- Depende de SuperPromotions e Tier 2 (carregado apos data/lib/super_promotions_tier2.lua)

SuperPromotions.TIER3_ARENA_CONFIG = {
	originX = 29600,
	originY = 28100,
	z = 7,
	spacing = 60,
	cols = 10,
	maxRadius = 11,
	durationSec = 480
}

SuperPromotions.TIER3_TRIALS = {
	[5] = {
		bossName = "Soberano Astral de Pyre",
		arenaName = "Santuário Astral da Chama Estelar",
		radius = 9,
		ground = 407,
		accentGround = 424,
		wallH = 1025,
		wallV = 1026,
		pillarItem = 1515,
		pillars = { {-5, -5}, {5, -5}, {-5, 5}, {5, 5} }
	},
	[6] = {
		bossName = "Soberano Astral de Sylvan",
		arenaName = "Santuário Astral da Seiva Cósmica",
		radius = 9,
		ground = 406,
		accentGround = 106,
		wallH = 1052,
		wallV = 1051,
		pillarItem = 1515,
		pillars = { {-5, -5}, {5, -5}, {-5, 5}, {5, 5} }
	},
	[7] = {
		bossName = "Soberano Astral de Valkor",
		arenaName = "Santuário Astral do Zênite Dourado",
		radius = 9,
		ground = 406,
		accentGround = 407,
		wallH = 1044,
		wallV = 1045,
		pillarItem = 1515,
		pillars = { {-5, -5}, {5, -5}, {-5, 5}, {5, 5} }
	},
	[8] = {
		bossName = "Soberano Astral de Ferron",
		arenaName = "Santuário Astral do Bastião Celeste",
		radius = 9,
		ground = 407,
		accentGround = 416,
		wallH = 1025,
		wallV = 1026,
		pillarItem = 1515,
		pillars = { {-5, -5}, {5, -5}, {-5, 5}, {5, 5} }
	},
	[21] = {
		bossName = "Soberano Astral de Kailor",
		arenaName = "Santuário Astral do Lótus Transcendente",
		radius = 9,
		ground = 406,
		accentGround = 424,
		wallH = 1025,
		wallV = 1026,
		pillarItem = 1515,
		pillars = { {-5, -5}, {5, -5}, {-5, 5}, {5, 5} }
	}
}

SuperPromotions.TIER3_BOSS_NAMES = {
	["soberano astral de pyre"] = true,
	["soberano astral de sylvan"] = true,
	["soberano astral de valkor"] = true,
	["soberano astral de ferron"] = true,
	["soberano astral de kailor"] = true
}

SuperPromotions.TIER3_SUMMON_P2 = "Astral Resonance"
SuperPromotions.TIER3_SUMMON_P3 = "Astral Singularity"

-- Criaturas apex de Soul War, Gnomprona (Primal) e Rotten Blood validadas em realmap-spawn.xml
SuperPromotions.TIER3_TRIAL_MONSTERS = {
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
	["hazardous phantom"] = true,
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

SuperPromotions.activeTier3Arenas = SuperPromotions.activeTier3Arenas or {}
SuperPromotions.activeTier3Bosses = SuperPromotions.activeTier3Bosses or {}

local function getTier3SlotOrigin(slotIdx)
	local cfg = SuperPromotions.TIER3_ARENA_CONFIG
	local idx0 = slotIdx - 1
	local col = idx0 % cfg.cols
	local row = math.floor(idx0 / cfg.cols)
	return Position(cfg.originX + col * cfg.spacing, cfg.originY + row * cfg.spacing, cfg.z)
end

local function getTier3SlotFromPos(pos)
	if not pos then
		return nil
	end
	local cfg = SuperPromotions.TIER3_ARENA_CONFIG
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

function SuperPromotions.isPositionInTier3ArenaRegion(pos)
	return getTier3SlotFromPos(pos) ~= nil
end

local function getTier3SavedReturnPos(player)
	local st = SuperPromotions.config.storages
	local rx = player:getStorageValue(st.tier3ReturnX)
	local ry = player:getStorageValue(st.tier3ReturnY)
	local rz = player:getStorageValue(st.tier3ReturnZ)
	if rx > 0 and ry > 0 and rz >= 0 then
		local p = Position(rx, ry, rz)
		if not SuperPromotions.isPositionInTier3ArenaRegion(p) and Tile(p) then
			return p
		end
	end
	return SuperPromotions.config.npcPos
end

local function clearTier3SavedReturnPos(player)
	local st = SuperPromotions.config.storages
	player:setStorageValue(st.tier3ReturnX, -1)
	player:setStorageValue(st.tier3ReturnY, -1)
	player:setStorageValue(st.tier3ReturnZ, -1)
end

local function cleanTier3ArenaSlotContents(slotIdx)
	local origin = getTier3SlotOrigin(slotIdx)
	local maxR = SuperPromotions.TIER3_ARENA_CONFIG.maxRadius
	local specs = Game.getSpectators(origin, false, false, maxR, maxR, maxR, maxR)
	if specs then
		for i = 1, #specs do
			local c = specs[i]
			if c and not c:isPlayer() then
				if c:isMonster() then
					SuperPromotions.activeTier3Bosses[c:getId()] = nil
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

local function releaseTier3ArenaSlot(slotIdx)
	local info = SuperPromotions.activeTier3Arenas[slotIdx]
	if info then
		if info.bossId then
			local b = Monster(info.bossId)
			if b then
				b:getPosition():sendMagicEffect(CONST_ME_POFF)
				b:remove()
			end
			SuperPromotions.activeTier3Bosses[info.bossId] = nil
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
		SuperPromotions.activeTier3Arenas[slotIdx] = nil
	end
	cleanTier3ArenaSlotContents(slotIdx)
end

function SuperPromotions.releaseTier3ArenasOwnedBy(ownerGuid)
	if not ownerGuid then
		return
	end
	for slotIdx, info in pairs(SuperPromotions.activeTier3Arenas) do
		if info.ownerGuid == ownerGuid then
			releaseTier3ArenaSlot(slotIdx)
		end
	end
end

local function allocateTier3ArenaSlot()
	for slotIdx = 1, 100 do
		local info = SuperPromotions.activeTier3Arenas[slotIdx]
		if not info then
			local origin = getTier3SlotOrigin(slotIdx)
			local maxR = SuperPromotions.TIER3_ARENA_CONFIG.maxRadius
			local specs = Game.getSpectators(origin, false, true, maxR, maxR, maxR, maxR)
			if not specs or #specs == 0 then
				return slotIdx
			end
		end
	end
	return nil
end

local function buildTier3ArenaSlot(slotIdx, parentVocId)
	local trial = SuperPromotions.TIER3_TRIALS[parentVocId]
	if not trial then
		return nil
	end
	local origin = getTier3SlotOrigin(slotIdx)
	local maxR = SuperPromotions.TIER3_ARENA_CONFIG.maxRadius
	local r = trial.radius

	cleanTier3ArenaSlotContents(slotIdx)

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

function SuperPromotions.giveTier3Catalyst(player)
	if SuperPromotions.findQuestItem(player, SuperPromotions.config.tier3CatalystItemId, SuperPromotions.config.tier3CatalystActionId) then
		return true
	end
	return SuperPromotions.deliverQuestItem(
		player,
		SuperPromotions.config.tier3CatalystItemId,
		SuperPromotions.config.tier3CatalystActionId,
		"Catalisador Astral",
		"Um cristal cósmico sintonizado às relíquias Nível 401+. Use-o (sem PZ Lock) para abrir seu Santuário Astral instanciado e enfrentar o Soberano Astral da sua linhagem."
	)
end

function SuperPromotions.giveTier3Core(player)
	if SuperPromotions.findQuestItem(player, SuperPromotions.config.tier3CoreItemId, SuperPromotions.config.tier3CoreActionId) then
		return true
	end
	return SuperPromotions.deliverQuestItem(
		player,
		SuperPromotions.config.tier3CoreItemId,
		SuperPromotions.config.tier3CoreActionId,
		"Núcleo Astral Desperto",
		"Extraído do Soberano Astral derrotado. Entregue a Archon Aurelius em Thais (32342, 32269, 6) e fale {astral} ou use próximo a ele para selar o Despertar Astral."
	)
end

local function findOnlineOwner(ownerGuid)
	for _, online in ipairs(Game.getPlayers()) do
		if online:getGuid() == ownerGuid then
			return online
		end
	end
	return nil
end

local function triggerTier3PhasesIfNeeded(slotIdx, info)
	if not info or not info.bossId then
		return
	end
	local boss = Monster(info.bossId)
	if not boss or boss:getHealth() <= 0 then
		return
	end
	local maxHp = boss:getMaxHealth()
	local curHp = boss:getHealth()
	local origin = getTier3SlotOrigin(slotIdx)

	if not info.phase2Triggered and curHp <= math.floor(maxHp * 0.60) then
		info.phase2Triggered = true
		info.addIds = info.addIds or {}
		for _, off in ipairs({ {-3, 0}, {3, 0} }) do
			local sPos = Position(origin.x + off[1], origin.y + off[2], origin.z)
			local add = Game.createMonster(SuperPromotions.TIER3_SUMMON_P2, sPos, true, false)
			if add then
				info.addIds[#info.addIds + 1] = add:getId()
				sPos:sendMagicEffect(CONST_ME_PURPLEENERGY)
			end
		end
		boss:getPosition():sendMagicEffect(CONST_ME_ENERGYAREA)
		local owner = findOnlineOwner(info.ownerGuid)
		if owner then
			owner:sendTextMessage(MESSAGE_EVENT_ADVANCE,
				"[Santuário Astral - Fase 2] O Soberano entrou em ressonância cósmica e manifestou duas Astral Resonances!")
		end
	end

	if not info.phase3Triggered and curHp <= math.floor(maxHp * 0.25) then
		info.phase3Triggered = true
		info.addIds = info.addIds or {}
		local sPos = Position(origin.x, origin.y, origin.z)
		local sing = Game.createMonster(SuperPromotions.TIER3_SUMMON_P3, sPos, true, false)
		if sing then
			info.addIds[#info.addIds + 1] = sing:getId()
			sPos:sendMagicEffect(CONST_ME_MORTAREA)
		end
		boss:getPosition():sendMagicEffect(CONST_ME_HOLYAREA)
		local owner = findOnlineOwner(info.ownerGuid)
		if owner then
			owner:sendTextMessage(MESSAGE_EVENT_ADVANCE,
				"[Santuário Astral - Fase Final] Sobrecarga estelar! Uma Astral Singularity irrompeu no centro do santuário!")
		end
	end
end

local function monitorTier3BossPhase(slotIdx, bossCid)
	local info = SuperPromotions.activeTier3Arenas[slotIdx]
	if not info or info.bossId ~= bossCid or (info.phase2Triggered and info.phase3Triggered) then
		return
	end
	triggerTier3PhasesIfNeeded(slotIdx, info)
	if not (info.phase2Triggered and info.phase3Triggered) then
		addEvent(monitorTier3BossPhase, 1200, slotIdx, bossCid)
	end
end

local function handleTier3ArenaTimeout(slotIdx)
	local info = SuperPromotions.activeTier3Arenas[slotIdx]
	if not info then
		return
	end
	local owner = findOnlineOwner(info.ownerGuid)
	releaseTier3ArenaSlot(slotIdx)
	if owner then
		local st = SuperPromotions.config.storages
		owner:setStorageValue(st.tier3InArena, -1)
		owner:setStorageValue(st.tier3ArenaSlot, -1)
		owner:setStorageValue(st.tier3TrialFailed, -1)
		clearTier3SavedReturnPos(owner)
		if SuperPromotions.isArenaStaff(owner) then
			owner:sendTextMessage(MESSAGE_EVENT_ADVANCE, "[Despertar Astral - Staff] O tempo desta instância expirou; como Staff, você permanece na arena.")
			return
		end
		local tPos = SuperPromotions.getSafeTemplePos(owner)
		owner:teleportTo(tPos)
		tPos:sendMagicEffect(CONST_ME_POFF)
		owner:sendTextMessage(MESSAGE_EVENT_ADVANCE,
			"[Santuário Astral] Tempo esgotado (derrota)! Você foi enviado ao templo e precisará solicitar um novo Catalisador Astral a Archon Aurelius.")
	end
end

local function teleportTier3PlayerAfterVictory(pid, slotIdx)
	local player = Player(pid)
	if player then
		local st = SuperPromotions.config.storages
		local dest = getTier3SavedReturnPos(player)
		clearTier3SavedReturnPos(player)
		player:setStorageValue(st.tier3InArena, -1)
		player:setStorageValue(st.tier3ArenaSlot, -1)
		if not SuperPromotions.isArenaStaff(player) then
			player:teleportTo(dest)
			dest:sendMagicEffect(CONST_ME_TELEPORT)
		end
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE,
			"[Despertar Astral] Você conquistou o Núcleo Astral Desperto! Fale {astral} com Archon Aurelius em Thais (32342, 32269, 6) ou use o Núcleo próximo a ele para selar o Despertar Astral!")
	end
	if slotIdx then
		releaseTier3ArenaSlot(slotIdx)
	end
end

function SuperPromotions.completeTier3Awakening(player)
	if not player or not player:isPlayer() then
		return false
	end
	local st = SuperPromotions.config.storages
	if not SuperPromotions.isSuperPromoted(player) then
		player:sendCancelMessage("Apenas personagens em uma Super Classe podem selar o Despertar Astral.")
		return false
	end
	if not SuperPromotions.hasTier2Unlocked(player) then
		player:sendCancelMessage("Conclua primeiro o Despertar Primordial (Tier 2 - Nível 550+) antes de selar o Despertar Astral.")
		return false
	end
	local reqLvl = SuperPromotions.config.tier3RequiredLevel or 700
	if player:getLevel() < reqLvl then
		player:sendCancelMessage("É necessário Nível " .. reqLvl .. "+ para suportar a essência do Despertar Astral.")
		return false
	end
	if player:getStorageValue(st.tier3Unlocked) == 1 then
		player:sendCancelMessage("Você já concluiu o Despertar Astral.")
		return false
	end
	if player:getStorageValue(st.tier3BossKilled) ~= 1 and player:getStorageValue(st.tier3Stage) ~= 3 then
		player:sendCancelMessage("Derrote primeiro o Soberano Astral da sua linhagem no Santuário Astral.")
		return false
	end

	local core = SuperPromotions.findQuestItem(player, SuperPromotions.config.tier3CoreItemId, SuperPromotions.config.tier3CoreActionId)
	if core then
		core:remove(1)
	end
	local catalyst = SuperPromotions.findQuestItem(player, SuperPromotions.config.tier3CatalystItemId, SuperPromotions.config.tier3CatalystActionId)
	if catalyst then
		catalyst:remove(1)
	end

	player:setStorageValue(st.tier3Unlocked, 1)
	player:setStorageValue(st.tier3Stage, 4)
	player:setStorageValue(st.tier3BossKilled, 1)
	player:setStorageValue(st.tier3TrialFailed, -1)

	if player.addAchievement then
		player:addAchievement("Astral Sovereign")
	end

	local pPos = player:getPosition()
	pPos:sendMagicEffect(CONST_ME_FIREWORK_BLUE or CONST_ME_FIREWORK_YELLOW)
	pPos:sendMagicEffect(CONST_ME_HOLYAREA)

	SuperPromotions.activeSignatures[player:getId()] = nil
	if SuperPromotions.syncAffinity then
		SuperPromotions.syncAffinity(player, true)
	end
	SuperPromotions.sanitizePlayerQuestItems(player)

	player:sendTextMessage(MESSAGE_EVENT_ADVANCE,
		"DESPERTAR ASTRAL CONCLUÍDO! Você despertou os Poderes Ocultos (Tier 3) de todas as relíquias Nível 401+ (Crypt, Sanguine e Moonsilver) e das evoluções Multi-Tier Tier 3 compatíveis com sua Super Classe!")
	player:save()
	return true
end

function SuperPromotions.onUseTier3Catalyst(player, item)
	if not player or not item or item:getActionId() ~= SuperPromotions.config.tier3CatalystActionId then
		return false
	end
	if not SuperPromotions.isQuestItemOwnedBy(player, item) then
		player:sendCancelMessage("Este Catalisador Astral está vinculado a outro personagem.")
		return true
	end
	local st = SuperPromotions.config.storages
	if not SuperPromotions.isSuperPromoted(player) then
		player:sendCancelMessage("Apenas Super Classes podem sintonizar este Catalisador Astral.")
		return true
	end
	if not SuperPromotions.hasTier2Unlocked(player) then
		player:sendCancelMessage("Conclua primeiro o Despertar Primordial (Tier 2 - Nível 550+) antes de abrir o Santuário Astral.")
		return true
	end
	local reqLvl = SuperPromotions.config.tier3RequiredLevel or 700
	if player:getLevel() < reqLvl then
		player:sendCancelMessage("Você precisa de Nível " .. reqLvl .. "+ para abrir o Santuário Astral.")
		return true
	end
	if player:getStorageValue(st.tier3Unlocked) == 1 then
		player:sendCancelMessage("Você já concluiu o Despertar Astral.")
		return true
	end
	if player:getStorageValue(st.tier3BossKilled) == 1 then
		player:sendCancelMessage("Você já derrotou o Soberano Astral. Fale {astral} com Archon Aurelius em Thais para concluir o Despertar Astral!")
		return true
	end
	if player:getStorageValue(st.tier3Kills) < (SuperPromotions.config.tier3RequiredKills or 40) then
		player:sendCancelMessage("Complete primeiro os " .. (SuperPromotions.config.tier3RequiredKills or 40) .. " abates da Sintonização Astral.")
		return true
	end
	if player:getStorageValue(st.tier3InArena) == 1
		or SuperPromotions.isPositionInTier3ArenaRegion(player:getPosition())
		or (SuperPromotions.isPositionInTier2ArenaRegion and SuperPromotions.isPositionInTier2ArenaRegion(player:getPosition())) then
		player:sendCancelMessage("Você já está dentro de um santuário instanciado!")
		return true
	end
	if player:isPzLocked() then
		player:sendCancelMessage("Aguarde seu PZ Lock encerrar antes de ativar o Catalisador Astral.")
		return true
	end

	local now = os.time()
	local lastSummon = player:getStorageValue(st.tier3Cooldown)
	local cdSec = SuperPromotions.config.tier3SummonCooldownSec or 60
	if lastSummon > 0 and (now - lastSummon) < cdSec then
		player:sendCancelMessage("Aguarde " .. (cdSec - (now - lastSummon)) .. "s para sintonizar um novo Santuário Astral.")
		return true
	end

	local vocId = player:getVocation():getId()
	local classInfo = SuperPromotions.getClassInfo(vocId)
	local parentVocId = classInfo and classInfo.parentVocId
	local trial = parentVocId and SuperPromotions.TIER3_TRIALS[parentVocId]
	if not trial then
		player:sendCancelMessage("Não foi possível identificar o Santuário Astral da sua linhagem.")
		return true
	end

	local guid = player:getGuid()
	SuperPromotions.releaseTier3ArenasOwnedBy(guid)

	local slotIdx = allocateTier3ArenaSlot()
	if not slotIdx then
		player:sendCancelMessage("Todos os santuários astrais estão ocupados no momento. Tente novamente em instantes.")
		return true
	end

	local origin = buildTier3ArenaSlot(slotIdx, parentVocId)
	if not origin then
		releaseTier3ArenaSlot(slotIdx)
		player:sendCancelMessage("Não foi possível preparar seu Santuário Astral instanciado.")
		return true
	end

	local playerSpawn = Position(origin.x, origin.y + math.max(4, trial.radius - 2), origin.z)
	local bossSpawn = Position(origin.x, origin.y - math.max(4, trial.radius - 3), origin.z)
	local boss = Game.createMonster(trial.bossName, bossSpawn, true, false)
	if not boss then
		releaseTier3ArenaSlot(slotIdx)
		player:sendCancelMessage("Falha ao invocar o soberano astral (" .. trial.bossName .. ").")
		return true
	end

	local retPos = player:getPosition()
	player:setStorageValue(st.tier3ReturnX, retPos.x)
	player:setStorageValue(st.tier3ReturnY, retPos.y)
	player:setStorageValue(st.tier3ReturnZ, retPos.z)
	player:setStorageValue(st.tier3InArena, 1)
	player:setStorageValue(st.tier3ArenaSlot, slotIdx)
	player:setStorageValue(st.tier3TrialFailed, -1)
	player:setStorageValue(st.tier3Cooldown, now)
	item:remove(1)

	local durSec = SuperPromotions.TIER3_ARENA_CONFIG.durationSec or 480
	SuperPromotions.activeTier3Arenas[slotIdx] = {
		ownerGuid = guid,
		bossId = boss:getId(),
		bossName = trial.bossName,
		phase2Triggered = false,
		phase3Triggered = false,
		addIds = {},
		deadline = now + durSec
	}
	SuperPromotions.activeTier3Bosses[boss:getId()] = {
		ownerGuid = guid,
		slotIdx = slotIdx
	}

	playerSpawn:sendMagicEffect(CONST_ME_TELEPORT)
	bossSpawn:sendMagicEffect(CONST_ME_PURPLEENERGY)
	player:teleportTo(playerSpawn)
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format(
		"[%s] Você entrou no Santuário Astral solo contra %s! Derrote-o em até %d minutos (morrer ou desconectar conta como derrota).",
		trial.arenaName, trial.bossName, math.floor(durSec / 60)
	))
	addEvent(monitorTier3BossPhase, 1200, slotIdx, boss:getId())
	return true
end

function SuperPromotions.onUseTier3Core(player, item)
	if not player or not item or item:getActionId() ~= SuperPromotions.config.tier3CoreActionId then
		return false
	end
	if not SuperPromotions.isQuestItemOwnedBy(player, item) then
		player:sendCancelMessage("Este Núcleo Astral está vinculado a outro personagem.")
		return true
	end
	local pos = player:getPosition()
	local npcPos = SuperPromotions.config.npcPos
	if not pos or pos.z ~= npcPos.z or pos:getDistance(npcPos) > 6 then
		player:sendCancelMessage("Leve o Núcleo Astral até Archon Aurelius em Thais (32342, 32269, 6) e fale {astral} ou use-o próximo a ele.")
		return true
	end
	SuperPromotions.completeTier3Awakening(player)
	return true
end

function SuperPromotions.onTier3Kill(player, target)
	if not player or not player:isPlayer() or not target or not target:isMonster() then
		return false
	end
	local st = SuperPromotions.config.storages
	local tName = target:getName():lower()

	if SuperPromotions.TIER3_BOSS_NAMES[tName] then
		local bossId = target:getId()
		local meta = SuperPromotions.activeTier3Bosses[bossId]
		SuperPromotions.activeTier3Bosses[bossId] = nil

		local ownerGuid = meta and meta.ownerGuid or nil
		local slotIdx = meta and meta.slotIdx or getTier3SlotFromPos(target:getPosition())
		local recipient = player
		if ownerGuid and player:getGuid() ~= ownerGuid then
			recipient = findOnlineOwner(ownerGuid)
		end

		local info = slotIdx and SuperPromotions.activeTier3Arenas[slotIdx]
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
			recipient:setStorageValue(st.tier3BossKilled, 1)
			recipient:setStorageValue(st.tier3Stage, 3)
			recipient:setStorageValue(st.tier3TrialFailed, -1)
			local cat = SuperPromotions.findQuestItem(recipient, SuperPromotions.config.tier3CatalystItemId, SuperPromotions.config.tier3CatalystActionId)
			if cat then
				cat:remove(1)
			end
			local reqKills = SuperPromotions.config.tier3RequiredKills or 40
			if recipient:getStorageValue(st.tier3Kills) < reqKills then
				recipient:setStorageValue(st.tier3Kills, reqKills)
			end
			SuperPromotions.giveTier3Core(recipient)
			recipient:getPosition():sendMagicEffect(CONST_ME_FIREWORK_BLUE or CONST_ME_FIREWORK_YELLOW)
			recipient:sendTextMessage(MESSAGE_EVENT_ADVANCE,
				"[Santuário Astral] Vitória gloriosa! Você extraiu o Núcleo Astral Desperto e retornará em instantes!")
			addEvent(teleportTier3PlayerAfterVictory, 2500, recipient:getId(), slotIdx)
		elseif slotIdx then
			releaseTier3ArenaSlot(slotIdx)
		end
		return true
	end

	if SuperPromotions.isSuperPromoted(player)
		and SuperPromotions.hasTier2Unlocked(player)
		and player:getLevel() >= (SuperPromotions.config.tier3RequiredLevel or 700)
		and player:getStorageValue(st.tier3Stage) == 1
		and SuperPromotions.TIER3_TRIAL_MONSTERS[tName] then
		local reqKills = SuperPromotions.config.tier3RequiredKills or 40
		local kills = math.max(0, player:getStorageValue(st.tier3Kills))
		if kills < reqKills then
			kills = kills + 1
			player:setStorageValue(st.tier3Kills, kills)
			if kills >= reqKills then
				player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format(
					"[Despertar Astral] Sintonização Astral %d/%d concluída! Retorne a Archon Aurelius em Thais (32342, 32269, 6) e diga {astral} para receber o Catalisador Astral!",
					kills, reqKills
				))
				player:getPosition():sendMagicEffect(CONST_ME_PURPLEENERGY)
			else
				player:sendTextMessage(MESSAGE_STATUS_CONSOLE_ORANGE, string.format(
					"[Despertar Astral] Sintonização Astral: %d/%d criaturas apex abatidas.", kills, reqKills
				))
			end
		end
	end
	return false
end

function SuperPromotions.onTier3Death(player)
	if not player then
		return
	end
	local st = SuperPromotions.config.storages
	if player:getStorageValue(st.tier3InArena) == 1 or SuperPromotions.isPositionInTier3ArenaRegion(player:getPosition()) then
		player:setStorageValue(st.tier3InArena, -1)
		player:setStorageValue(st.tier3ArenaSlot, -1)
		if not SuperPromotions.isArenaStaff(player) and player:getStorageValue(st.tier3BossKilled) ~= 1 then
			player:setStorageValue(st.tier3TrialFailed, 1)
		end
		clearTier3SavedReturnPos(player)
		SuperPromotions.releaseTier3ArenasOwnedBy(player:getGuid())
	end
end

function SuperPromotions.onTier3Logout(player)
	if not player then
		return
	end
	local st = SuperPromotions.config.storages
	local inside = player:getStorageValue(st.tier3InArena) == 1 or SuperPromotions.isPositionInTier3ArenaRegion(player:getPosition())
	if inside then
		SuperPromotions.releaseTier3ArenasOwnedBy(player:getGuid())
		player:setStorageValue(st.tier3InArena, -1)
		player:setStorageValue(st.tier3ArenaSlot, -1)
		if not SuperPromotions.isArenaStaff(player) then
			if player:getStorageValue(st.tier3BossKilled) ~= 1 then
				player:setStorageValue(st.tier3TrialFailed, 1)
				player:teleportTo(SuperPromotions.getSafeTemplePos(player))
			else
				player:teleportTo(getTier3SavedReturnPos(player))
			end
		end
		clearTier3SavedReturnPos(player)
	end
end

function SuperPromotions.onTier3Login(player)
	if not player or not player:isPlayer() then
		return
	end
	local st = SuperPromotions.config.storages
	local inArena = player:getStorageValue(st.tier3InArena) == 1
	local insideRegion = SuperPromotions.isPositionInTier3ArenaRegion(player:getPosition())
	local killed = player:getStorageValue(st.tier3BossKilled) == 1
	local isStaff = SuperPromotions.isArenaStaff(player)

	if inArena or (insideRegion and not killed) then
		SuperPromotions.releaseTier3ArenasOwnedBy(player:getGuid())
		player:setStorageValue(st.tier3InArena, -1)
		player:setStorageValue(st.tier3ArenaSlot, -1)
		player:setStorageValue(st.tier3TrialFailed, -1)
		clearTier3SavedReturnPos(player)
		if not isStaff then
			local tPos = SuperPromotions.getSafeTemplePos(player)
			player:teleportTo(tPos)
			tPos:sendMagicEffect(CONST_ME_POFF)
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE,
				"[Santuário Astral] Você desconectou durante o duelo (considerado derrota). Fale {astral} com Archon Aurelius em Thais para obter um novo Catalisador Astral.")
		end
	elseif insideRegion and killed then
		SuperPromotions.releaseTier3ArenasOwnedBy(player:getGuid())
		local dest = getTier3SavedReturnPos(player)
		clearTier3SavedReturnPos(player)
		player:setStorageValue(st.tier3InArena, -1)
		player:setStorageValue(st.tier3ArenaSlot, -1)
		if not isStaff then
			player:teleportTo(dest)
			dest:sendMagicEffect(CONST_ME_TELEPORT)
		end
	elseif player:getStorageValue(st.tier3TrialFailed) == 1 then
		player:setStorageValue(st.tier3TrialFailed, -1)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE,
			"[Santuário Astral] Você foi derrotado na provação do Despertar Astral. Fale {astral} com Archon Aurelius em Thais (32342, 32269, 6) para solicitar um novo Catalisador Astral.")
	end

	if player.addAchievement and player:getStorageValue(st.tier3Unlocked) == 1 then
		player:addAchievement("Astral Sovereign")
	end
end

function SuperPromotions.onTier3Tick()
	local now = os.time()
	for slotIdx, info in pairs(SuperPromotions.activeTier3Arenas) do
		if info.deadline and now >= info.deadline then
			handleTier3ArenaTimeout(slotIdx)
		else
			triggerTier3PhasesIfNeeded(slotIdx, info)
			local origin = getTier3SlotOrigin(slotIdx)
			local maxR = SuperPromotions.TIER3_ARENA_CONFIG.maxRadius
			local specs = Game.getSpectators(origin, false, true, maxR, maxR, maxR, maxR)
			if specs then
				for i = 1, #specs do
					local sp = specs[i]
					if sp and sp:isPlayer() and sp:getGuid() ~= info.ownerGuid and not SuperPromotions.isArenaStaff(sp) then
						local tPos = SuperPromotions.getSafeTemplePos(sp)
						sp:teleportTo(tPos)
						sp:sendCancelMessage("Este Santuário Astral pertence a outro jogador.")
					end
				end
			end
		end
	end
end
