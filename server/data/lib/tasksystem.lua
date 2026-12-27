TaskSystem = TaskSystem or {}

TaskSystem.config = {
	opcode = 57,
	modalId = 7820,
	maxActiveTasks = 3,
	bossCooldownSeconds = 60,
	buttons = {
		select = 1,
		boss = 2,
		cancel = 3,
		close = 4
	},
	storages = {
		taskPoints = 78200,
		bossPoints = 78201,
		bossCooldown = 78202,
		arenaIn = 78203,
		arenaSlot = 78204,
		returnX = 78205,
		returnY = 78206,
		returnZ = 78207,
		arenaDeadline = 78208,
		progressBase = 78210,       -- IDs 1..20 -> 78211..78230
		completionsBase = 78240,    -- IDs 1..20 -> 78241..78260
		progressBaseHigh = 79080,   -- IDs 21..40 -> 79101..79120
		completionsBaseHigh = 79110 -- IDs 21..40 -> 79131..79150
	},
	ranks = {
		{ points = 0,   name = "Iniciante" },
		{ points = 10,  name = "Batedor" },
		{ points = 25,  name = "Caçador" },
		{ points = 50,  name = "Veterano" },
		{ points = 90,  name = "Mestre Caçador" },
		{ points = 150, name = "Lenda da Caça" },
		{ points = 240, name = "Grão-Mestre" }
	},
	tasks = {
		-- Tier 1: Iniciante (Lv 8 - 49)
		{ id = 1,  tier = 1, tierLabel = "Iniciante (Lv 8+)",    name = "Crocodiles",                 creatures = {"crocodile"}, required = 150, minLevel = 8,   bonusRatio = 0.18, maxLevelFrac = 0.35, baseMoney = 3500,   taskPoints = 2, bossPoints = 1, boss = "The Snapper" },
		{ id = 2,  tier = 1, tierLabel = "Iniciante (Lv 8+)",    name = "Tarantulas",                 creatures = {"tarantula"}, required = 150, minLevel = 8,   bonusRatio = 0.18, maxLevelFrac = 0.35, baseMoney = 4500,   taskPoints = 2, bossPoints = 1, boss = "Hide" },
		{ id = 3,  tier = 1, tierLabel = "Iniciante (Lv 8+)",    name = "Minotaurs",                  creatures = {"minotaur", "minotaur archer", "minotaur guard", "minotaur mage"}, required = 200, minLevel = 8, bonusRatio = 0.18, maxLevelFrac = 0.35, baseMoney = 5500, taskPoints = 3, bossPoints = 1, boss = "The Horned Fox" },
		{ id = 4,  tier = 1, tierLabel = "Iniciante (Lv 20+)",   name = "Carniphilas",                creatures = {"carniphila"}, required = 150, minLevel = 20, bonusRatio = 0.18, maxLevelFrac = 0.35, baseMoney = 6500,   taskPoints = 3, bossPoints = 1, boss = "Deathbine" },
		{ id = 5,  tier = 1, tierLabel = "Iniciante (Lv 20+)",   name = "Mammoths",                   creatures = {"mammoth"}, required = 150, minLevel = 20,    bonusRatio = 0.18, maxLevelFrac = 0.35, baseMoney = 6500,   taskPoints = 3, bossPoints = 1, boss = "The Bloodtusk" },
		{ id = 6,  tier = 1, tierLabel = "Iniciante (Lv 25+)",   name = "Apes & Merlkins",            creatures = {"kongra", "sibang", "merlkin"}, required = 200, minLevel = 25, bonusRatio = 0.18, maxLevelFrac = 0.35, baseMoney = 8000, taskPoints = 3, bossPoints = 1, boss = "Hairman the Huge" },
		{ id = 7,  tier = 1, tierLabel = "Iniciante (Lv 35+)",   name = "Pirates",                    creatures = {"pirate marauder", "pirate cutthroat", "pirate buccaneer", "pirate corsair"}, required = 220, minLevel = 35, bonusRatio = 0.19, maxLevelFrac = 0.38, baseMoney = 9500, taskPoints = 4, bossPoints = 1, boss = "Brutus Bloodbeard" },

		-- Tier 2: Intermediario (Lv 50 - 119)
		{ id = 8,  tier = 2, tierLabel = "Intermediário (Lv 50+)", name = "Ancient Scarabs",          creatures = {"ancient scarab"}, required = 200, minLevel = 50, bonusRatio = 0.20, maxLevelFrac = 0.40, baseMoney = 14000, taskPoints = 4, bossPoints = 1, boss = "Fleshcrawler" },
		{ id = 9,  tier = 2, tierLabel = "Intermediário (Lv 50+)", name = "Bonebeasts",               creatures = {"bonebeast"}, required = 200, minLevel = 50,      bonusRatio = 0.20, maxLevelFrac = 0.40, baseMoney = 12000, taskPoints = 4, bossPoints = 1, boss = "Ribstride" },
		{ id = 10, tier = 2, tierLabel = "Intermediário (Lv 50+)", name = "Mutated Rats",             creatures = {"mutated rat"}, required = 200, minLevel = 50,    bonusRatio = 0.20, maxLevelFrac = 0.40, baseMoney = 13500, taskPoints = 4, bossPoints = 1, boss = "Esmeralda" },
		{ id = 11, tier = 2, tierLabel = "Intermediário (Lv 50+)", name = "Ice Golems",               creatures = {"ice golem"}, required = 200, minLevel = 50,      bonusRatio = 0.20, maxLevelFrac = 0.40, baseMoney = 12000, taskPoints = 4, bossPoints = 1, boss = "Shardhead" },
		{ id = 12, tier = 2, tierLabel = "Intermediário (Lv 55+)", name = "Crystal Spiders",          creatures = {"crystal spider"}, required = 220, minLevel = 55, bonusRatio = 0.20, maxLevelFrac = 0.40, baseMoney = 15000, taskPoints = 5, bossPoints = 1, boss = "The Bloodweb" },
		{ id = 13, tier = 2, tierLabel = "Intermediário (Lv 60+)", name = "Necromancers",             creatures = {"necromancer", "priestess"}, required = 250, minLevel = 60, bonusRatio = 0.20, maxLevelFrac = 0.40, baseMoney = 18000, taskPoints = 5, bossPoints = 1, boss = "Necropharus" },
		{ id = 14, tier = 2, tierLabel = "Intermediário (Lv 80+)", name = "Giant Spiders",            creatures = {"giant spider"}, required = 280, minLevel = 80,   bonusRatio = 0.20, maxLevelFrac = 0.42, baseMoney = 25000, taskPoints = 6, bossPoints = 1, boss = "The Old Widow" },
		{ id = 15, tier = 2, tierLabel = "Intermediário (Lv 80+)", name = "Dragons & Dragon Lords",   creatures = {"dragon", "dragon lord"}, required = 300, minLevel = 80, bonusRatio = 0.21, maxLevelFrac = 0.42, baseMoney = 30000, taskPoints = 6, bossPoints = 1, boss = "Demodras" },
		{ id = 16, tier = 2, tierLabel = "Intermediário (Lv 95+)", name = "Wyrms & Elder Wyrms",      creatures = {"wyrm", "elder wyrm"}, required = 280, minLevel = 95, bonusRatio = 0.21, maxLevelFrac = 0.42, baseMoney = 34000, taskPoints = 7, bossPoints = 1, boss = "Tyrn" },

		-- Tier 3: Avancado (Lv 120 - 219)
		{ id = 17, tier = 3, tierLabel = "Avançado (Lv 120+)",     name = "Sea Serpents",             creatures = {"sea serpent", "young sea serpent"}, required = 320, minLevel = 120, bonusRatio = 0.22, maxLevelFrac = 0.44, baseMoney = 45000, taskPoints = 8, bossPoints = 1, boss = "Leviathan" },
		{ id = 18, tier = 3, tierLabel = "Avançado (Lv 130+)",     name = "Hydras",                   creatures = {"hydra"}, required = 300, minLevel = 130,          bonusRatio = 0.22, maxLevelFrac = 0.44, baseMoney = 48000, taskPoints = 8, bossPoints = 1, boss = "The Many" },
		{ id = 19, tier = 3, tierLabel = "Avançado (Lv 150+)",     name = "Serpent Spawns & Medusas", creatures = {"serpent spawn", "medusa"}, required = 320, minLevel = 150, bonusRatio = 0.22, maxLevelFrac = 0.45, baseMoney = 55000, taskPoints = 9, bossPoints = 1, boss = "The Noxious Spawn" },
		{ id = 20, tier = 3, tierLabel = "Avançado (Lv 150+)",     name = "Frost Dragons",            creatures = {"frost dragon"}, required = 300, minLevel = 150,   bonusRatio = 0.22, maxLevelFrac = 0.45, baseMoney = 52000, taskPoints = 9, bossPoints = 1, boss = "Gelidrazah" },
		{ id = 21, tier = 3, tierLabel = "Avançado (Lv 160+)",     name = "Hellspawns & Plaguesmiths",creatures = {"hellspawn", "plaguesmith"}, required = 320, minLevel = 160, bonusRatio = 0.22, maxLevelFrac = 0.45, baseMoney = 58000, taskPoints = 9, bossPoints = 1, boss = "Flameborn" },
		{ id = 22, tier = 3, tierLabel = "Avançado (Lv 170+)",     name = "Behemoths",                creatures = {"behemoth"}, required = 300, minLevel = 170,       bonusRatio = 0.22, maxLevelFrac = 0.45, baseMoney = 60000, taskPoints = 10, bossPoints = 1, boss = "Stonecracker" },
		{ id = 23, tier = 3, tierLabel = "Avançado (Lv 180+)",     name = "Lizard Chosen & Zaoguns",  creatures = {"lizard chosen", "lizard zaogun", "lizard high guard"}, required = 350, minLevel = 180, bonusRatio = 0.22, maxLevelFrac = 0.45, baseMoney = 62000, taskPoints = 10, bossPoints = 1, boss = "Fazzrah" },

		-- Tier 4: Elite (Lv 200 - 299)
		{ id = 24, tier = 4, tierLabel = "Elite (Lv 200+)",        name = "Hellhounds",               creatures = {"hellhound"}, required = 260, minLevel = 200,      bonusRatio = 0.23, maxLevelFrac = 0.46, baseMoney = 65000, taskPoints = 11, bossPoints = 1, boss = "Kerberos" },
		{ id = 25, tier = 4, tierLabel = "Elite (Lv 200+)",        name = "Ghastly Dragons",          creatures = {"ghastly dragon"}, required = 300, minLevel = 200, bonusRatio = 0.23, maxLevelFrac = 0.46, baseMoney = 70000, taskPoints = 11, bossPoints = 1, boss = "Ethershreck" },
		{ id = 26, tier = 4, tierLabel = "Elite (Lv 220+)",        name = "Draken Warmasters & Elite",creatures = {"draken warmaster", "draken spellweaver", "draken elite", "draken abomination"}, required = 350, minLevel = 220, bonusRatio = 0.24, maxLevelFrac = 0.48, baseMoney = 78000, taskPoints = 12, bossPoints = 1, boss = "Paiz the Pauperizer" },
		{ id = 27, tier = 4, tierLabel = "Elite (Lv 240+)",        name = "Grim Reapers",             creatures = {"grim reaper"}, required = 350, minLevel = 240,    bonusRatio = 0.24, maxLevelFrac = 0.48, baseMoney = 82000, taskPoints = 12, bossPoints = 1, boss = "Tormentor" },
		{ id = 28, tier = 4, tierLabel = "Elite (Lv 250+)",        name = "Demons",                   creatures = {"demon"}, required = 350, minLevel = 250,          bonusRatio = 0.24, maxLevelFrac = 0.48, baseMoney = 90000, taskPoints = 13, bossPoints = 1, boss = "Ungreez" },
		{ id = 29, tier = 4, tierLabel = "Elite (Lv 260+)",        name = "Glooth Bandits & Brigands",creatures = {"glooth bandit", "glooth brigand"}, required = 400, minLevel = 260, bonusRatio = 0.24, maxLevelFrac = 0.48, baseMoney = 95000, taskPoints = 13, bossPoints = 1, boss = "Tanjis" },

		-- Tier 5: End-Game (Lv 300 - 400+)
		{ id = 30, tier = 5, tierLabel = "End-Game (Lv 300+)",     name = "Asuras (Palácio)",         creatures = {"dawnfire asura", "midnight asura", "frost flower asura", "true dawnfire asura", "true midnight asura", "true frost flower asura"}, required = 400, minLevel = 300, bonusRatio = 0.25, maxLevelFrac = 0.50, baseMoney = 110000, taskPoints = 15, bossPoints = 1, boss = "Furyosa" },
		{ id = 31, tier = 5, tierLabel = "End-Game (Lv 320+)",     name = "Roshamuul (Frazzle & Silencer)", creatures = {"frazzlemaw", "silencer"}, required = 400, minLevel = 320, bonusRatio = 0.25, maxLevelFrac = 0.50, baseMoney = 120000, taskPoints = 16, bossPoints = 1, boss = "Horadron" },
		{ id = 32, tier = 5, tierLabel = "End-Game (Lv 340+)",     name = "Roshamuul Profundo",       creatures = {"guzzlemaw", "choking fear", "retching horror"}, required = 380, minLevel = 340, bonusRatio = 0.25, maxLevelFrac = 0.50, baseMoney = 130000, taskPoints = 17, bossPoints = 1, boss = "Terofar" },
		{ id = 33, tier = 5, tierLabel = "End-Game (Lv 360+)",     name = "Otherworld (Vexclaw & Grime)", creatures = {"vexclaw", "grimeleech", "hellflayer"}, required = 400, minLevel = 360, bonusRatio = 0.25, maxLevelFrac = 0.50, baseMoney = 145000, taskPoints = 18, bossPoints = 1, boss = "The Pale Count" },
		{ id = 34, tier = 5, tierLabel = "End-Game (Lv 380+)",     name = "Undead Dragons & Torturers", creatures = {"undead dragon", "dark torturer", "blightwalker"}, required = 350, minLevel = 380, bonusRatio = 0.25, maxLevelFrac = 0.50, baseMoney = 150000, taskPoints = 18, bossPoints = 1, boss = "Zanakeph" }
	}
}

TaskSystem.ARENA_CONFIG = {
	originX = 28700,
	originY = 28100,
	z = 7,
	spacing = 60,
	cols = 10,
	slots = 100,
	maxRadius = 10,
	durationSec = 300,
	wallH = 1025,
	wallV = 1026
}

TaskSystem.ARENA_ARCHETYPES = {
	knight = {
		radius = 7,
		ground = 431,
		accentGround = 424,
		pillars = {}
	},
	paladin = {
		radius = 9,
		ground = 414,
		accentGround = 406,
		pillars = { {-5, -5}, {5, -5}, {-5, 5}, {5, 5} }
	},
	mage = {
		radius = 9,
		ground = 407,
		accentGround = 406,
		pillars = { {-5, -5}, {5, -5}, {-5, 5}, {5, 5} }
	}
}

TaskSystem.clientUsers = TaskSystem.clientUsers or {}
TaskSystem.lastKillMonsterId = TaskSystem.lastKillMonsterId or {}
TaskSystem.activeArenas = TaskSystem.activeArenas or {}
TaskSystem.activeBosses = TaskSystem.activeBosses or {}
TaskSystem.creatureIndex = {}

for i = 1, #TaskSystem.config.tasks do
	local task = TaskSystem.config.tasks[i]
	for j = 1, #task.creatures do
		local cname = task.creatures[j]:lower()
		TaskSystem.creatureIndex[cname] = TaskSystem.creatureIndex[cname] or {}
		table.insert(TaskSystem.creatureIndex[cname], task)
	end
end

local function getTaskAvgMonsterExp(task)
	if task._avgExp then
		return task._avgExp
	end
	local sum = 0
	local count = 0
	for i = 1, #task.creatures do
		local mt = MonsterType(task.creatures[i])
		if mt then
			local exp = mt:getExperience()
			if exp and exp > 0 then
				sum = sum + exp
				count = count + 1
			end
		end
	end
	task._avgExp = count > 0 and math.floor(sum / count) or 100
	return task._avgExp
end

function TaskSystem.computeRewards(player, task)
	local avgExp = getTaskAvgMonsterExp(task)
	local expReward, rawExp, capExp, stageMult
	if ExpRate and ExpRate.getDynamicQuestExp then
		expReward, rawExp, capExp, stageMult = ExpRate.getDynamicQuestExp(
			player, avgExp, task.required, task.bonusRatio or 0.20, task.maxLevelFrac or 0.45
		)
	else
		stageMult = Game.getExperienceStage(player:getLevel())
		expReward = math.floor(avgExp * task.required * (task.bonusRatio or 0.20) * stageMult)
	end

	local lootRate = math.max(1, configManager.getNumber(configKeys.RATE_LOOT))
	local lootScale = math.max(1.0, math.min(2.5, lootRate / 2))
	local moneyReward = math.floor((task.baseMoney or 5000) * lootScale)
	local taskPtsReward = task.taskPoints or 2
	local isFirstTime = TaskSystem.getCompletions(player, task.id) == 0
	if isFirstTime then
		moneyReward = math.floor(moneyReward * 1.25)
		taskPtsReward = taskPtsReward + 1
	end

	return {
		exp = expReward,
		money = moneyReward,
		taskPoints = taskPtsReward,
		bossPoints = task.bossPoints or 1,
		isFirstTime = isFirstTime,
		stageMult = stageMult,
		avgMonsterExp = avgExp
	}
end

function TaskSystem.getTaskById(taskId)
	return TaskSystem.config.tasks[taskId]
end

function TaskSystem.findTaskByName(query)
	local cleaned = string.trim(query or ""):lower()
	if cleaned == "" then
		return nil
	end
	local numId = tonumber(cleaned)
	if numId and TaskSystem.config.tasks[numId] then
		return TaskSystem.config.tasks[numId]
	end
	for i = 1, #TaskSystem.config.tasks do
		local task = TaskSystem.config.tasks[i]
		if task.name:lower() == cleaned or task.boss:lower() == cleaned then
			return task
		end
	end
	for i = 1, #TaskSystem.config.tasks do
		local task = TaskSystem.config.tasks[i]
		if task.name:lower():find(cleaned, 1, true) or task.boss:lower():find(cleaned, 1, true) then
			return task
		end
	end
	return nil
end

function TaskSystem.getTaskPoints(player)
	return math.max(0, player:getStorageValue(TaskSystem.config.storages.taskPoints))
end

function TaskSystem.addTaskPoints(player, amount)
	player:setStorageValue(TaskSystem.config.storages.taskPoints, TaskSystem.getTaskPoints(player) + amount)
end

function TaskSystem.getBossPoints(player)
	return math.max(0, player:getStorageValue(TaskSystem.config.storages.bossPoints))
end

function TaskSystem.addBossPoints(player, amount)
	player:setStorageValue(TaskSystem.config.storages.bossPoints, math.max(0, TaskSystem.getBossPoints(player) + amount))
end

function TaskSystem.getRankName(points)
	local rankName = TaskSystem.config.ranks[1].name
	for i = 1, #TaskSystem.config.ranks do
		if points >= TaskSystem.config.ranks[i].points then
			rankName = TaskSystem.config.ranks[i].name
		end
	end
	return rankName
end

local function getProgressStorageKey(taskId)
	if taskId <= 20 then
		return TaskSystem.config.storages.progressBase + taskId
	end
	return TaskSystem.config.storages.progressBaseHigh + taskId
end

local function getCompletionsStorageKey(taskId)
	if taskId <= 20 then
		return TaskSystem.config.storages.completionsBase + taskId
	end
	return TaskSystem.config.storages.completionsBaseHigh + taskId
end

function TaskSystem.getProgress(player, taskId)
	return player:getStorageValue(getProgressStorageKey(taskId))
end

function TaskSystem.setProgress(player, taskId, value)
	player:setStorageValue(getProgressStorageKey(taskId), value)
end

function TaskSystem.getCompletions(player, taskId)
	return math.max(0, player:getStorageValue(getCompletionsStorageKey(taskId)))
end

function TaskSystem.addCompletion(player, taskId)
	player:setStorageValue(getCompletionsStorageKey(taskId), TaskSystem.getCompletions(player, taskId) + 1)
end

function TaskSystem.getActiveTasks(player)
	local active = {}
	for i = 1, #TaskSystem.config.tasks do
		local task = TaskSystem.config.tasks[i]
		local progress = TaskSystem.getProgress(player, task.id)
		if progress >= 0 then
			active[#active + 1] = { task = task, kills = progress }
		end
	end
	return active
end

function TaskSystem.startTask(player, taskId)
	local task = TaskSystem.getTaskById(taskId)
	if not task then
		return false, "Tarefa inválida."
	end

	if player:getLevel() < task.minLevel then
		return false, string.format("Você precisa ser nível %d+ para iniciar '%s'.", task.minLevel, task.name)
	end

	if TaskSystem.getProgress(player, task.id) >= 0 then
		return false, string.format("A task '%s' já está ativa (%d/%d).", task.name, TaskSystem.getProgress(player, task.id), task.required)
	end

	local active = TaskSystem.getActiveTasks(player)
	if #active >= TaskSystem.config.maxActiveTasks then
		return false, string.format("Você já tem %d tasks ativas (máximo %d). Conclua ou cancele uma antes.", #active, TaskSystem.config.maxActiveTasks)
	end

	TaskSystem.setProgress(player, task.id, 0)
	local rew = TaskSystem.computeRewards(player, task)
	local msg = string.format(
		"[Task] '%s' iniciada! Meta: %d (%s). Recompensa estimada: %d XP, %d gp, +%d Task Pts, Boss: %s.",
		task.name, task.required, table.concat(task.creatures, ", "), rew.exp, rew.money, rew.taskPoints, task.boss
	)
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, msg)
	return true, string.format("Task '%s' iniciada!", task.name)
end

function TaskSystem.cancelTask(player, taskId)
	local task = TaskSystem.getTaskById(taskId)
	if not task then
		return false, "Tarefa inválida."
	end

	if TaskSystem.getProgress(player, task.id) < 0 then
		return false, string.format("A task '%s' não está ativa no momento.", task.name)
	end

	TaskSystem.setProgress(player, task.id, -1)
	local msg = string.format("Task '%s' cancelada.", task.name)
	player:sendTextMessage(MESSAGE_STATUS_CONSOLE_BLUE, "[Task] " .. msg)
	return true, msg
end

function TaskSystem.claimTask(player, taskId)
	local task = TaskSystem.getTaskById(taskId)
	if not task then
		return false, "Tarefa inválida."
	end

	local kills = TaskSystem.getProgress(player, task.id)
	if kills < 0 then
		return false, string.format("A task '%s' não está ativa.", task.name)
	end
	if kills < task.required then
		return false, string.format("Ainda faltam %d abates para concluir '%s' (%d/%d).", task.required - kills, task.name, kills, task.required)
	end

	local rew = TaskSystem.computeRewards(player, task)

	TaskSystem.setProgress(player, task.id, -1)
	TaskSystem.addCompletion(player, task.id)
	TaskSystem.addTaskPoints(player, rew.taskPoints)
	TaskSystem.addBossPoints(player, rew.bossPoints)

	if rew.exp > 0 then
		player:addExperience(rew.exp, true)
	end
	if rew.money > 0 then
		player:setBankBalance(player:getBankBalance() + rew.money)
	end
	player:getPosition():sendMagicEffect(CONST_ME_FIREWORK_BLUE)

	local totalPts = TaskSystem.getTaskPoints(player)
	local totalBossPts = TaskSystem.getBossPoints(player)
	local firstTag = rew.isFirstTime and " (Bônus 1ª Conclusão!)" or ""

	local msg = string.format(
		"[Task] '%s' concluída%s! +%d XP, +%d gp (banco), +%d Task Pts (Total: %d - %s) e +%d Boss Pt (Total: %d). Boss '%s' liberado!",
		task.name, firstTag, rew.exp, rew.money, rew.taskPoints, totalPts, TaskSystem.getRankName(totalPts), rew.bossPoints, totalBossPts, task.boss
	)
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, msg)
	return true, string.format("'%s' resgatada! +%d XP e +%d gp no banco.", task.name, rew.exp, rew.money)
end

local function getArenaSlotOrigin(slotIdx)
	local cfg = TaskSystem.ARENA_CONFIG
	local idx0 = slotIdx - 1
	local col = idx0 % cfg.cols
	local row = math.floor(idx0 / cfg.cols)
	return Position(cfg.originX + col * cfg.spacing, cfg.originY + row * cfg.spacing, cfg.z)
end

local function getArenaSlotFromPos(pos)
	if not pos then
		return nil
	end
	local cfg = TaskSystem.ARENA_CONFIG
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
	if col < 0 or col >= cfg.cols or row < 0 or row >= math.ceil(cfg.slots / cfg.cols) then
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

function TaskSystem.isArenaStaff(player)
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
	return Position(32369, 32241, 7)
end

local function getSavedReturnPos(player)
	local st = TaskSystem.config.storages
	local rx = player:getStorageValue(st.returnX)
	local ry = player:getStorageValue(st.returnY)
	local rz = player:getStorageValue(st.returnZ)
	if rx > 0 and ry > 0 and rz >= 0 then
		local p = Position(rx, ry, rz)
		if not isPositionInArenaRegion(p) and Tile(p) then
			return p
		end
	end
	return getSafeTemplePos(player)
end

local function clearSavedReturnPos(player)
	local st = TaskSystem.config.storages
	player:setStorageValue(st.returnX, -1)
	player:setStorageValue(st.returnY, -1)
	player:setStorageValue(st.returnZ, -1)
end

local function cleanArenaSlotContents(slotIdx)
	local origin = getArenaSlotOrigin(slotIdx)
	local maxR = TaskSystem.ARENA_CONFIG.maxRadius
	for dx = -maxR, maxR do
		for dy = -maxR, maxR do
			local tile = Tile(Position(origin.x + dx, origin.y + dy, origin.z))
			if tile then
				local creatures = tile:getCreatures()
				if creatures then
					for i = 1, #creatures do
						local creature = creatures[i]
						if creature and creature:isMonster() then
							creature:remove()
						end
					end
				end
				local items = tile:getItems()
				if items then
					for i = 1, #items do
						local item = items[i]
						if item then
							item:remove()
						end
					end
				end
			end
		end
	end
end

local function buildArenaSlot(slotIdx, archetype)
	local origin = getArenaSlotOrigin(slotIdx)
	local maxR = TaskSystem.ARENA_CONFIG.maxRadius
	cleanArenaSlotContents(slotIdx)

	for dx = -maxR, maxR do
		for dy = -maxR, maxR do
			local pos = Position(origin.x + dx, origin.y + dy, origin.z)
			local tile = Tile(pos) or Game.createTile(pos, true)
			if tile then
				local desiredGround = archetype.ground
				if math.abs(dx) <= 2 and math.abs(dy) <= 2 then
					desiredGround = archetype.accentGround
				end
				local ground = tile:getGround()
				if ground and ground:getId() ~= desiredGround then
					ground:remove()
					ground = nil
				end
				if not ground and math.abs(dx) <= archetype.radius and math.abs(dy) <= archetype.radius then
					tile:addItem(desiredGround, 1, FLAG_NOLIMIT)
				end
				if math.abs(dx) <= archetype.radius and math.abs(dy) <= archetype.radius then
					if dx == -archetype.radius or dx == archetype.radius then
						tile:addItem(TaskSystem.ARENA_CONFIG.wallV, 1, FLAG_NOLIMIT)
					elseif dy == -archetype.radius or dy == archetype.radius then
						tile:addItem(TaskSystem.ARENA_CONFIG.wallH, 1, FLAG_NOLIMIT)
					end
				end
			end
		end
	end

	for _, pOff in ipairs(archetype.pillars) do
		local tile = Tile(Position(origin.x + pOff[1], origin.y + pOff[2], origin.z))
		if tile then
			tile:addItem(1515, 1, FLAG_NOLIMIT)
		end
	end
	return origin
end

local function releaseArenaSlot(slotIdx)
	local info = TaskSystem.activeArenas[slotIdx]
	if info then
		TaskSystem.activeArenas[slotIdx] = nil
		TaskSystem.activeBosses[info.bossId] = nil
	end
	cleanArenaSlotContents(slotIdx)
end

local function releaseArenasOwnedBy(guid)
	for slotIdx, info in pairs(TaskSystem.activeArenas) do
		if info.ownerGuid == guid then
			releaseArenaSlot(slotIdx)
		end
	end
end

local function isArenaSlotBusy(slotIdx)
	local info = TaskSystem.activeArenas[slotIdx]
	if not info then
		return false
	end
	if info.deadline and os.time() > info.deadline then
		releaseArenaSlot(slotIdx)
		return false
	end
	return true
end

local function allocateArenaSlot()
	for slotIdx = 1, TaskSystem.ARENA_CONFIG.slots do
		if not isArenaSlotBusy(slotIdx) then
			return slotIdx
		end
	end
	return nil
end

local function getArenaArchetype(vocId)
	if vocId == 4 or vocId == 8 or vocId == 17 or vocId == 18 or vocId == 20 or vocId == 21 or vocId == 22 or vocId == 23 then
		return TaskSystem.ARENA_ARCHETYPES.knight
	end
	if vocId == 3 or vocId == 7 or vocId == 15 or vocId == 16 then
		return TaskSystem.ARENA_ARCHETYPES.paladin
	end
	return TaskSystem.ARENA_ARCHETYPES.mage
end

local function teleportPlayerAfterVictory(playerId, slotIdx)
	local player = Player(playerId)
	if player then
		local dest = getSavedReturnPos(player)
		clearSavedReturnPos(player)
		player:setStorageValue(TaskSystem.config.storages.arenaIn, -1)
		player:setStorageValue(TaskSystem.config.storages.arenaSlot, -1)
		player:getPosition():sendMagicEffect(CONST_ME_TELEPORT)
		player:teleportTo(dest)
		dest:sendMagicEffect(CONST_ME_HOLYAREA)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "[Task Boss] Boss derrotado! Voce retornou ao ponto de origem.")
	end
	releaseArenaSlot(slotIdx)
end

local function handleArenaTimeout(slotIdx)
	local info = TaskSystem.activeArenas[slotIdx]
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
		local st = TaskSystem.config.storages
		owner:setStorageValue(st.arenaIn, -1)
		owner:setStorageValue(st.arenaSlot, -1)
		clearSavedReturnPos(owner)
		if TaskSystem.isArenaStaff(owner) then
			owner:sendTextMessage(MESSAGE_EVENT_ADVANCE, "[Task Boss - Staff] Tempo esgotado; a instancia foi limpa sem teleportar.")
			return
		end
		local temple = getSafeTemplePos(owner)
		owner:teleportTo(temple)
		temple:sendMagicEffect(CONST_ME_POFF)
		owner:sendTextMessage(MESSAGE_EVENT_ADVANCE, "[Task Boss] Tempo esgotado na arena. Voce foi enviado ao templo.")
	end
end

function TaskSystem.summonBoss(player, taskId)
	local task = TaskSystem.getTaskById(taskId)
	if not task then
		return false, "Tarefa inválida."
	end

	if TaskSystem.getCompletions(player, task.id) <= 0 then
		return false, string.format("Conclua '%s' ao menos 1 vez para desbloquear o boss %s.", task.name, task.boss)
	end

	local bossPoints = TaskSystem.getBossPoints(player)
	if bossPoints < 1 then
		return false, "Você precisa de 1 Boss Point para invocar este boss."
	end

	local pos = player:getPosition()
	local tile = Tile(pos)
	if tile and tile:hasFlag(TILESTATE_PROTECTIONZONE) then
		return false, "Saia da Protection Zone (PZ) para invocar o boss da task."
	end

	local cooldown = player:getStorageValue(TaskSystem.config.storages.bossCooldown) - os.time()
	if cooldown > 0 then
		return false, string.format("Aguarde %d segundo(s) antes de invocar outro boss.", cooldown)
	end

	local st = TaskSystem.config.storages
	if player:getStorageValue(st.arenaIn) == 1 or isPositionInArenaRegion(pos) then
		return false, "Voce ja esta dentro de uma arena de boss da task."
	end
	if player:isPzLocked() then
		return false, "Aguarde seu PZ Lock encerrar antes de entrar na arena."
	end
	if not MonsterType(task.boss) then
		return false, "O boss desta task nao esta registrado no servidor."
	end

	local guid = player:getGuid()
	releaseArenasOwnedBy(guid)
	local slotIdx = allocateArenaSlot()
	if not slotIdx then
		return false, "Todas as arenas de boss estao ocupadas. Tente novamente em instantes."
	end

	local archetype = getArenaArchetype(player:getVocation():getId())
	local origin = buildArenaSlot(slotIdx, archetype)
	if not origin then
		releaseArenaSlot(slotIdx)
		return false, "Nao foi possivel preparar a arena instanciada."
	end

	local playerSpawn = Position(origin.x, origin.y + archetype.radius - 2, origin.z)
	local bossSpawn = Position(origin.x, origin.y - archetype.radius + 3, origin.z)
	local boss = Game.createMonster(task.boss, bossSpawn, true, false)
	if not boss then
		releaseArenaSlot(slotIdx)
		return false, "Falha ao invocar o boss nesta arena."
	end

	local now = os.time()
	local deadline = now + TaskSystem.ARENA_CONFIG.durationSec
	local bossId = boss:getId()
	player:setStorageValue(st.returnX, pos.x)
	player:setStorageValue(st.returnY, pos.y)
	player:setStorageValue(st.returnZ, pos.z)
	player:setStorageValue(st.arenaIn, 1)
	player:setStorageValue(st.arenaSlot, slotIdx)
	player:setStorageValue(st.arenaDeadline, deadline)
	TaskSystem.activeArenas[slotIdx] = {
		ownerGuid = guid,
		ownerId = player:getId(),
		bossId = bossId,
		deadline = deadline
	}
	TaskSystem.activeBosses[bossId] = slotIdx
	addEvent(handleArenaTimeout, TaskSystem.ARENA_CONFIG.durationSec * 1000, slotIdx)

	TaskSystem.addBossPoints(player, -1)
	player:setStorageValue(TaskSystem.config.storages.bossCooldown, os.time() + TaskSystem.config.bossCooldownSeconds)
	bossSpawn:sendMagicEffect(CONST_ME_TELEPORT)
	pos:sendMagicEffect(CONST_ME_MORTAREA)
	player:teleportTo(playerSpawn)
	playerSpawn:sendMagicEffect(CONST_ME_HOLYAREA)

	local msg = string.format("[Task Boss] %s apareceu! (-1 Boss Point | Restantes: %d).", task.boss, TaskSystem.getBossPoints(player))
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, msg)
	return true, string.format("Boss %s invocado em arena solo!", task.boss)
end

function TaskSystem.canCreditKill(player, target)
	if not player or not target or not target:isMonster() or target:getMaster() then
		return false
	end
	if target:getName():lower() == "training monk" then
		return false
	end
	local pid = player:getId()
	local tid = target:getId()
	if TaskSystem.lastKillMonsterId[pid] == tid then
		return false
	end
	local pPos = player:getPosition()
	local tPos = target:getPosition()
	if pPos.z ~= tPos.z or getDistanceBetween(pPos, tPos) > 14 then
		return false
	end
	local dmgMap = target:getDamageMap()
	if dmgMap and dmgMap[pid] then
		return true
	end
	local party = player:getParty()
	if party and dmgMap then
		local leader = party:getLeader()
		if leader and dmgMap[leader:getId()] then
			return true
		end
		for _, member in ipairs(party:getMembers()) do
			if dmgMap[member:getId()] then
				return true
			end
		end
	end
	return false
end

function TaskSystem.onKill(player, target)
	TaskSystem.handleKill(player, target)
	if not player or not target or not target:isMonster() then
		return
	end
	local slotIdx = TaskSystem.activeBosses[target:getId()]
	if not slotIdx then
		return
	end
	local info = TaskSystem.activeArenas[slotIdx]
	if not info or info.ownerGuid ~= player:getGuid() then
		return
	end
	TaskSystem.activeBosses[target:getId()] = nil
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE,
		"[Task Boss] Boss derrotado! Voce tem 5 segundos para recolher o loot antes do retorno.")
	addEvent(teleportPlayerAfterVictory, 5000, player:getId(), slotIdx)
end

function TaskSystem.handleKill(player, target)
	if not TaskSystem.canCreditKill(player, target) then
		return
	end

	local monsterName = target:getName():lower()
	local matchedTasks = TaskSystem.creatureIndex[monsterName]
	if not matchedTasks then
		return
	end

	local pid = player:getId()
	local tid = target:getId()
	local updated = false

	for i = 1, #matchedTasks do
		local task = matchedTasks[i]
		local kills = TaskSystem.getProgress(player, task.id)
		if kills >= 0 and kills < task.required then
			TaskSystem.lastKillMonsterId[pid] = tid
			kills = kills + 1
			TaskSystem.setProgress(player, task.id, kills)
			updated = true

			local percent = math.floor((kills / task.required) * 100)
			player:sendTextMessage(
				MESSAGE_STATUS_SMALL,
				string.format("[Task] %s: %d / %d (%d%%)", task.name, kills, task.required, percent)
			)

			if kills >= task.required then
				player:getPosition():sendMagicEffect(CONST_ME_MAGIC_GREEN)
				player:sendTextMessage(
					MESSAGE_EVENT_ADVANCE,
					string.format("[Task] '%s' CONCLUÍDA (%d/%d)! Abra !task para resgatar e liberar '%s'!", task.name, kills, task.required, task.boss)
				)
			elseif kills == math.floor(task.required * 0.25) or kills == math.floor(task.required * 0.5) or kills == math.floor(task.required * 0.75) then
				player:sendTextMessage(
					MESSAGE_STATUS_CONSOLE_BLUE,
					string.format("[Task] Progresso de '%s': %d/%d (%d%%).", task.name, kills, task.required, percent)
				)
			end
		end
	end

	if updated and TaskSystem.clientUsers[pid] then
		-- Sincronia leve apenas se o cliente pediu/estiver usando; UI atualiza em cliques/refresh
	end
end

function TaskSystem.buildClientPayload(player, feedbackMsg, okFlag)
	local pts = TaskSystem.getTaskPoints(player)
	local bossPts = TaskSystem.getBossPoints(player)
	local active = TaskSystem.getActiveTasks(player)
	local stageMult = ExpRate and ExpRate.getStageMultiplier(player) or Game.getExperienceStage(player:getLevel())
	local bossCd = math.max(0, player:getStorageValue(TaskSystem.config.storages.bossCooldown) - os.time())

	local list = {}
	for i = 1, #TaskSystem.config.tasks do
		local task = TaskSystem.config.tasks[i]
		local progress = TaskSystem.getProgress(player, task.id)
		local completions = TaskSystem.getCompletions(player, task.id)
		local rew = TaskSystem.computeRewards(player, task)
		local status = "available"
		if progress >= task.required then
			status = "ready"
		elseif progress >= 0 then
			status = "active"
		elseif player:getLevel() < task.minLevel then
			status = "locked"
		end
		list[#list + 1] = {
			id = task.id,
			tier = task.tier,
			tierLabel = task.tierLabel,
			name = task.name,
			creatures = table.concat(task.creatures, ", "),
			required = task.required,
			progress = math.max(0, progress),
			completions = completions,
			minLevel = task.minLevel,
			exp = rew.exp,
			money = rew.money,
			taskPoints = rew.taskPoints,
			bossPoints = rew.bossPoints,
			isFirstTime = rew.isFirstTime,
			boss = task.boss,
			status = status
		}
	end

	return {
		action = "state",
		ok = okFlag ~= false,
		feedback = feedbackMsg or "",
		playerLevel = player:getLevel(),
		stageMult = stageMult,
		taskPoints = pts,
		bossPoints = bossPts,
		bossCooldown = bossCd,
		rank = TaskSystem.getRankName(pts),
		activeCount = #active,
		maxActive = TaskSystem.config.maxActiveTasks,
		tasks = list
	}
end

function TaskSystem.sendClientState(player, feedbackMsg, okFlag)
	if not OpcodeJson or not player then
		return false
	end
	return OpcodeJson.send(player, TaskSystem.config.opcode, TaskSystem.buildClientPayload(player, feedbackMsg, okFlag))
end

function TaskSystem.openUI(player)
	if not player then
		return false
	end
	if TaskSystem.clientUsers[player:getId()] and OpcodeJson then
		local payload = TaskSystem.buildClientPayload(player, "", true)
		payload.action = "open"
		return OpcodeJson.send(player, TaskSystem.config.opcode, payload)
	end
	return TaskSystem.openWindow(player)
end

function TaskSystem.handleExtendedOpcode(player, opcode, buffer)
	if opcode ~= TaskSystem.config.opcode then
		return false
	end
	TaskSystem.clientUsers[player:getId()] = true
	local req = OpcodeJson and OpcodeJson.decodeFlat(buffer) or {}
	local action = tostring(req.action or "")

	if action == "hello" then
		return true
	end

	if SystemToggles and not SystemToggles.isEnabled("task_system") then
		TaskSystem.sendClientState(player, "O Task System está temporariamente desativado pela administração.", false)
		return true
	end

	if action == "open" or action == "refresh" then
		TaskSystem.sendClientState(player, "", true)
		return true
	end

	local taskId = tonumber(req.taskId) or 0
	if action == "start" then
		local ok, msg = TaskSystem.startTask(player, taskId)
		TaskSystem.sendClientState(player, msg, ok)
		return true
	elseif action == "claim" then
		local ok, msg = TaskSystem.claimTask(player, taskId)
		TaskSystem.sendClientState(player, msg, ok)
		return true
	elseif action == "boss" then
		local ok, msg = TaskSystem.summonBoss(player, taskId)
		TaskSystem.sendClientState(player, msg, ok)
		return true
	elseif action == "cancel" then
		local ok, msg = TaskSystem.cancelTask(player, taskId)
		TaskSystem.sendClientState(player, msg, ok)
		return true
	end

	return true
end

function TaskSystem.onLogout(player)
	if player then
		local pid = player:getId()
		TaskSystem.clientUsers[pid] = nil
		TaskSystem.lastKillMonsterId[pid] = nil
		local st = TaskSystem.config.storages
		local inside = player:getStorageValue(st.arenaIn) == 1 or isPositionInArenaRegion(player:getPosition())
		if inside then
			local returnPos = getSavedReturnPos(player)
			releaseArenasOwnedBy(player:getGuid())
			player:setStorageValue(st.arenaIn, -1)
			player:setStorageValue(st.arenaSlot, -1)
			player:setStorageValue(st.arenaDeadline, -1)
			clearSavedReturnPos(player)
			if not TaskSystem.isArenaStaff(player) then
				player:teleportTo(returnPos)
			end
		end
	end
	return true
end

function TaskSystem.onDeath(player)
	if not player then
		return
	end
	local st = TaskSystem.config.storages
	local inside = player:getStorageValue(st.arenaIn) == 1 or isPositionInArenaRegion(player:getPosition())
	if inside then
		releaseArenasOwnedBy(player:getGuid())
		player:setStorageValue(st.arenaIn, -1)
		player:setStorageValue(st.arenaSlot, -1)
		player:setStorageValue(st.arenaDeadline, -1)
		clearSavedReturnPos(player)
	end
end

function TaskSystem.openWindow(player)
	local pts = TaskSystem.getTaskPoints(player)
	local bossPts = TaskSystem.getBossPoints(player)
	local active = TaskSystem.getActiveTasks(player)

	local header = string.format(
		"Rank: %s (%d Task Pts) | Boss Points: %d | Tasks Ativas: %d/%d\nSelecione uma task para Iniciar, Resgatar ou Enfrentar o Boss:",
		TaskSystem.getRankName(pts), pts, bossPts, #active, TaskSystem.config.maxActiveTasks
	)

	local window = ModalWindow(TaskSystem.config.modalId, "Task System - Missões de Caça", header)

	for i = 1, #TaskSystem.config.tasks do
		local task = TaskSystem.config.tasks[i]
		local progress = TaskSystem.getProgress(player, task.id)
		local completions = TaskSystem.getCompletions(player, task.id)
		local label

		if progress >= task.required then
			label = string.format("[PRONTA] %s (%d/%d) - Resgatar!", task.name, progress, task.required)
		elseif progress >= 0 then
			label = string.format("[ATIVA] %s (%d/%d) - Boss: %s", task.name, progress, task.required, task.boss)
		elseif completions > 0 then
			label = string.format("[BOSS OK] %s (Lv %d+) %dx - Boss: %s", task.name, task.minLevel, task.required, task.boss)
		else
			label = string.format("%s (Lv %d+) %dx - Boss: %s", task.name, task.minLevel, task.required, task.boss)
		end

		window:addChoice(task.id, label)
	end

	window:addButton(TaskSystem.config.buttons.select, "Iniciar/Resgatar")
	window:addButton(TaskSystem.config.buttons.boss, "Enfrentar Boss")
	window:addButton(TaskSystem.config.buttons.cancel, "Cancelar")
	window:addButton(TaskSystem.config.buttons.close, "Fechar")
	window:setDefaultEnterButton(TaskSystem.config.buttons.select)
	window:setDefaultEscapeButton(TaskSystem.config.buttons.close)

	window:sendToPlayer(player)
end
