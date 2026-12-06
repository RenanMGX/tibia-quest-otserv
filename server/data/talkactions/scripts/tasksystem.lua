local function sendStatus(player)
	local pts = TaskSystem.getTaskPoints(player)
	local bossPts = TaskSystem.getBossPoints(player)
	local active = TaskSystem.getActiveTasks(player)

	player:sendTextMessage(
		MESSAGE_STATUS_CONSOLE_BLUE,
		string.format("[Task] Rank: %s | Task Points: %d | Boss Points: %d | Ativas: %d/%d",
			TaskSystem.getRankName(pts), pts, bossPts, #active, TaskSystem.config.maxActiveTasks
		)
	)

	if #active == 0 then
		player:sendTextMessage(MESSAGE_STATUS_CONSOLE_BLUE, "[Task] Você não tem tasks ativas. Digite !task para escolher suas missões.")
		return
	end

	for i = 1, #active do
		local entry = active[i]
		local pct = math.floor((entry.kills / entry.task.required) * 100)
		local readyText = entry.kills >= entry.task.required and " [PRONTA - use !task claim]" or ""
		player:sendTextMessage(
			MESSAGE_STATUS_CONSOLE_BLUE,
			string.format("  - %s: %d/%d (%d%%) | Boss: %s%s", entry.task.name, entry.kills, entry.task.required, pct, entry.task.boss, readyText)
		)
	end
end

function onSay(player, words, param)
	if not TaskSystem or (SystemToggles and not SystemToggles.isEnabled("task_system")) then
		player:sendCancelMessage("O Task System está temporariamente desativado pela administração.")
		return false
	end

	local cleaned = string.trim(param or "")
	if cleaned == "" then
		TaskSystem.openWindow(player)
		return false
	end

	local spacePos = cleaned:find("%s+")
	local action = (spacePos and cleaned:sub(1, spacePos - 1) or cleaned):lower()
	local arg = spacePos and string.trim(cleaned:sub(spacePos + 1)) or ""

	if action == "status" or action == "info" or action == "list" or action == "lista" then
		sendStatus(player)
		return false
	end

	if action == "claim" or action == "resgatar" or action == "finalizar" then
		local active = TaskSystem.getActiveTasks(player)
		local claimedAny = false
		for i = 1, #active do
			if active[i].kills >= active[i].task.required then
				TaskSystem.claimTask(player, active[i].task.id)
				claimedAny = true
			end
		end
		if not claimedAny then
			player:sendCancelMessage("Você não possui nenhuma task concluída para resgatar no momento.")
		end
		return false
	end

	if action == "boss" then
		if arg == "" then
			player:sendTextMessage(MESSAGE_STATUS_CONSOLE_BLUE, "[Task] Uso: !task boss <nome da task ou boss>. Exemplo: !task boss tarantulas (ou abra !task).")
			return false
		end
		local task = TaskSystem.findTaskByName(arg)
		if not task then
			player:sendCancelMessage("Task ou boss não encontrado.")
			return false
		end
		local ok, err = TaskSystem.summonBoss(player, task.id)
		if not ok and err then
			player:sendCancelMessage(err)
		end
		return false
	end

	if action == "cancel" or action == "cancelar" then
		if arg == "" then
			player:sendTextMessage(MESSAGE_STATUS_CONSOLE_BLUE, "[Task] Uso: !task cancel <nome da task>. Exemplo: !task cancel crocodiles")
			return false
		end
		local task = TaskSystem.findTaskByName(arg)
		if not task then
			player:sendCancelMessage("Task não encontrada.")
			return false
		end
		local ok, err = TaskSystem.cancelTask(player, task.id)
		if not ok and err then
			player:sendCancelMessage(err)
		end
		return false
	end

	player:sendTextMessage(MESSAGE_STATUS_CONSOLE_BLUE, "[Task] Comandos: !task (abre janela), !task status, !task claim, !task boss <nome>, !task cancel <nome>.")
	return false
end
