TaskSystem = TaskSystem or {}

TaskSystem.config = {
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
		progressBase = 78210,    -- 78211..78230
		completionsBase = 78240  -- 78241..78260
	},
	ranks = {
		{ points = 0,   name = "Iniciante" },
		{ points = 10,  name = "Batedor" },
		{ points = 25,  name = "Caçador" },
		{ points = 50,  name = "Veterano" },
		{ points = 90,  name = "Mestre Caçador" },
		{ points = 150, name = "Lenda da Caça" }
	},
	tasks = {
		{
			id = 1,
			name = "Crocodiles",
			creatures = {"crocodile"},
			required = 150,
			minLevel = 8,
			exp = 15000,
			money = 5000,
			taskPoints = 2,
			bossPoints = 1,
			boss = "The Snapper"
		},
		{
			id = 2,
			name = "Tarantulas",
			creatures = {"tarantula"},
			required = 150,
			minLevel = 8,
			exp = 20000,
			money = 7500,
			taskPoints = 2,
			bossPoints = 1,
			boss = "Hide"
		},
		{
			id = 3,
			name = "Minotaurs",
			creatures = {"minotaur", "minotaur archer", "minotaur guard", "minotaur mage"},
			required = 200,
			minLevel = 8,
			exp = 25000,
			money = 10000,
			taskPoints = 3,
			bossPoints = 1,
			boss = "The Horned Fox"
		},
		{
			id = 4,
			name = "Carniphilas",
			creatures = {"carniphila"},
			required = 150,
			minLevel = 20,
			exp = 30000,
			money = 12000,
			taskPoints = 3,
			bossPoints = 1,
			boss = "Deathbine"
		},
		{
			id = 5,
			name = "Mammoths",
			creatures = {"mammoth"},
			required = 150,
			minLevel = 20,
			exp = 30000,
			money = 12000,
			taskPoints = 3,
			bossPoints = 1,
			boss = "The Bloodtusk"
		},
		{
			id = 6,
			name = "Ancient Scarabs",
			creatures = {"ancient scarab"},
			required = 200,
			minLevel = 50,
			exp = 70000,
			money = 25000,
			taskPoints = 4,
			bossPoints = 1,
			boss = "Fleshcrawler"
		},
		{
			id = 7,
			name = "Bonebeasts",
			creatures = {"bonebeast"},
			required = 200,
			minLevel = 50,
			exp = 65000,
			money = 22000,
			taskPoints = 4,
			bossPoints = 1,
			boss = "Ribstride"
		},
		{
			id = 8,
			name = "Mutated Rats",
			creatures = {"mutated rat"},
			required = 200,
			minLevel = 50,
			exp = 75000,
			money = 25000,
			taskPoints = 4,
			bossPoints = 1,
			boss = "Esmeralda"
		},
		{
			id = 9,
			name = "Ice Golems",
			creatures = {"ice golem"},
			required = 200,
			minLevel = 50,
			exp = 65000,
			money = 22000,
			taskPoints = 4,
			bossPoints = 1,
			boss = "Shardhead"
		},
		{
			id = 10,
			name = "Necromancers",
			creatures = {"necromancer", "priestess"},
			required = 250,
			minLevel = 60,
			exp = 110000,
			money = 35000,
			taskPoints = 5,
			bossPoints = 1,
			boss = "Necropharus"
		},
		{
			id = 11,
			name = "Giant Spiders",
			creatures = {"giant spider"},
			required = 300,
			minLevel = 80,
			exp = 160000,
			money = 50000,
			taskPoints = 6,
			bossPoints = 1,
			boss = "The Old Widow"
		},
		{
			id = 12,
			name = "Dragons & Dragon Lords",
			creatures = {"dragon", "dragon lord"},
			required = 300,
			minLevel = 80,
			exp = 200000,
			money = 60000,
			taskPoints = 6,
			bossPoints = 1,
			boss = "Demodras"
		},
		{
			id = 13,
			name = "Sea Serpents",
			creatures = {"sea serpent", "young sea serpent"},
			required = 350,
			minLevel = 120,
			exp = 300000,
			money = 85000,
			taskPoints = 8,
			bossPoints = 1,
			boss = "Leviathan"
		},
		{
			id = 14,
			name = "Hellhounds",
			creatures = {"hellhound"},
			required = 250,
			minLevel = 130,
			exp = 380000,
			money = 100000,
			taskPoints = 9,
			bossPoints = 1,
			boss = "Kerberos"
		},
		{
			id = 15,
			name = "Ghastly Dragons",
			creatures = {"ghastly dragon"},
			required = 300,
			minLevel = 130,
			exp = 450000,
			money = 120000,
			taskPoints = 10,
			bossPoints = 1,
			boss = "Ethershreck"
		}
	}
}

-- Indice rapido: nome da criatura em minusculo -> lista de tasks
TaskSystem.creatureIndex = {}
for i = 1, #TaskSystem.config.tasks do
	local task = TaskSystem.config.tasks[i]
	for j = 1, #task.creatures do
		local cname = task.creatures[j]:lower()
		TaskSystem.creatureIndex[cname] = TaskSystem.creatureIndex[cname] or {}
		table.insert(TaskSystem.creatureIndex[cname], task)
	end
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

function TaskSystem.getProgress(player, taskId)
	return player:getStorageValue(TaskSystem.config.storages.progressBase + taskId)
end

function TaskSystem.setProgress(player, taskId, value)
	player:setStorageValue(TaskSystem.config.storages.progressBase + taskId, value)
end

function TaskSystem.getCompletions(player, taskId)
	return math.max(0, player:getStorageValue(TaskSystem.config.storages.completionsBase + taskId))
end

function TaskSystem.addCompletion(player, taskId)
	player:setStorageValue(TaskSystem.config.storages.completionsBase + taskId, TaskSystem.getCompletions(player, taskId) + 1)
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
		return false, string.format("Você precisa ser nível %d ou superior para iniciar a task '%s'.", task.minLevel, task.name)
	end

	if TaskSystem.getProgress(player, task.id) >= 0 then
		return false, string.format("A task '%s' já está ativa (%d/%d).", task.name, TaskSystem.getProgress(player, task.id), task.required)
	end

	local active = TaskSystem.getActiveTasks(player)
	if #active >= TaskSystem.config.maxActiveTasks then
		return false, string.format("Você já tem %d tasks ativas (máximo %d). Conclua ou cancele uma antes de pegar outra.", #active, TaskSystem.config.maxActiveTasks)
	end

	TaskSystem.setProgress(player, task.id, 0)
	player:sendTextMessage(
		MESSAGE_EVENT_ADVANCE,
		string.format("[Task] Tarefa '%s' iniciada! Mate %d criaturas (%s). Recompensa: %d XP, %d gp, +%d Task Pts e +%d Boss Pt (Boss: %s).",
			task.name, task.required, table.concat(task.creatures, ", "), task.exp, task.money, task.taskPoints, task.bossPoints, task.boss
		)
	)
	return true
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
	player:sendTextMessage(MESSAGE_STATUS_CONSOLE_BLUE, string.format("[Task] Tarefa '%s' cancelada.", task.name))
	return true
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
		return false, string.format("Você ainda precisa matar mais %d criatura(s) para concluir '%s' (%d/%d).", task.required - kills, task.name, kills, task.required)
	end

	-- Reseta task ativa e entrega recompensas
	TaskSystem.setProgress(player, task.id, -1)
	TaskSystem.addCompletion(player, task.id)
	TaskSystem.addTaskPoints(player, task.taskPoints)
	TaskSystem.addBossPoints(player, task.bossPoints)

	player:addExperience(task.exp, true)
	player:addMoney(task.money)
	player:getPosition():sendMagicEffect(CONST_ME_FIREWORK_BLUE)

	local totalPts = TaskSystem.getTaskPoints(player)
	local totalBossPts = TaskSystem.getBossPoints(player)

	player:sendTextMessage(
		MESSAGE_EVENT_ADVANCE,
		string.format(
			"[Task] '%s' concluída! Recebido: +%d XP, +%d gp, +%d Task Points (Total: %d - %s) e +%d Boss Point (Total: %d). Boss '%s' liberado!",
			task.name, task.exp, task.money, task.taskPoints, totalPts, TaskSystem.getRankName(totalPts), task.bossPoints, totalBossPts, task.boss
		)
	)
	return true
end

function TaskSystem.summonBoss(player, taskId)
	local task = TaskSystem.getTaskById(taskId)
	if not task then
		return false, "Tarefa inválida."
	end

	if TaskSystem.getCompletions(player, task.id) <= 0 then
		return false, string.format("Conclua a task '%s' pelo menos uma vez para desbloquear o boss %s.", task.name, task.boss)
	end

	local bossPoints = TaskSystem.getBossPoints(player)
	if bossPoints < 1 then
		return false, "Você não possui Boss Points suficientes (necessário: 1). Conclua tasks para ganhar Boss Points."
	end

	local pos = player:getPosition()
	local tile = Tile(pos)
	if tile and tile:hasFlag(TILESTATE_PROTECTIONZONE) then
		return false, "Você precisa sair da Protection Zone (PZ) para invocar o boss da task."
	end

	local cooldown = player:getStorageValue(TaskSystem.config.storages.bossCooldown) - os.time()
	if cooldown > 0 then
		return false, string.format("Aguarde %d segundo(s) antes de invocar outro boss de task.", cooldown)
	end

	local boss = Game.createMonster(task.boss, pos, true, false)
	if not boss then
		return false, "Não há espaço livre ao seu redor para invocar o boss. Tente em uma área mais aberta."
	end

	TaskSystem.addBossPoints(player, -1)
	player:setStorageValue(TaskSystem.config.storages.bossCooldown, os.time() + TaskSystem.config.bossCooldownSeconds)
	boss:getPosition():sendMagicEffect(CONST_ME_TELEPORT)
	pos:sendMagicEffect(CONST_ME_MORTAREA)

	player:sendTextMessage(
		MESSAGE_EVENT_ADVANCE,
		string.format("[Task Boss] %s apareceu! (-1 Boss Point | Restantes: %d). Boa sorte na batalha!", task.boss, TaskSystem.getBossPoints(player))
	)
	return true
end

function TaskSystem.handleKill(player, target)
	if not target or not target:isMonster() or target:getMaster() then
		return
	end

	local monsterName = target:getName():lower()
	local matchedTasks = TaskSystem.creatureIndex[monsterName]
	if not matchedTasks then
		return
	end

	for i = 1, #matchedTasks do
		local task = matchedTasks[i]
		local kills = TaskSystem.getProgress(player, task.id)
		if kills >= 0 and kills < task.required then
			kills = kills + 1
			TaskSystem.setProgress(player, task.id, kills)

			local percent = math.floor((kills / task.required) * 100)
			-- Contador na tela em tempo real (barra inferior)
			player:sendTextMessage(
				MESSAGE_STATUS_SMALL,
				string.format("[Task] %s: %d / %d (%d%%)", task.name, kills, task.required, percent)
			)

			if kills >= task.required then
				player:getPosition():sendMagicEffect(CONST_ME_MAGIC_GREEN)
				player:sendTextMessage(
					MESSAGE_EVENT_ADVANCE,
					string.format("[Task] '%s' CONCLUÍDA (%d/%d)! Digite !task para resgatar sua recompensa e liberar o boss %s!", task.name, kills, task.required, task.boss)
				)
			elseif kills == math.floor(task.required * 0.25) or kills == math.floor(task.required * 0.5) or kills == math.floor(task.required * 0.75) then
				player:sendTextMessage(
					MESSAGE_STATUS_CONSOLE_BLUE,
					string.format("[Task] Progresso de '%s': %d/%d (%d%%).", task.name, kills, task.required, percent)
				)
			end
		end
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
