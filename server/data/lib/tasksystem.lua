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

TaskSystem.clientUsers = TaskSystem.clientUsers or {}
TaskSystem.lastKillMonsterId = TaskSystem.lastKillMonsterId or {}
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

	local boss = Game.createMonster(task.boss, pos, true, false)
	if not boss then
		return false, "Sem espaço livre ao redor para invocar o boss. Tente em uma área mais aberta."
	end

	TaskSystem.addBossPoints(player, -1)
	player:setStorageValue(TaskSystem.config.storages.bossCooldown, os.time() + TaskSystem.config.bossCooldownSeconds)
	boss:getPosition():sendMagicEffect(CONST_ME_TELEPORT)
	pos:sendMagicEffect(CONST_ME_MORTAREA)

	local msg = string.format("[Task Boss] %s apareceu! (-1 Boss Point | Restantes: %d).", task.boss, TaskSystem.getBossPoints(player))
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, msg)
	return true, string.format("Boss %s invocado!", task.boss)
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
	end
	return true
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
