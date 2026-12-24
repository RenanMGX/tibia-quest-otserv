function onKill(player, target)
	if TaskSystem and (not SystemToggles or SystemToggles.isEnabled("task_system")) then
		TaskSystem.onKill(player, target)
	end
	return true
end

function onExtendedOpcode(player, opcode, buffer)
	if TaskSystem and opcode == TaskSystem.config.opcode then
		TaskSystem.handleExtendedOpcode(player, opcode, buffer)
	end
	return true
end

function onLogout(player)
	if TaskSystem then
		TaskSystem.onLogout(player)
	end
	return true
end

function onDeath(player)
	if TaskSystem then
		TaskSystem.onDeath(player)
	end
	return true
end

function onModalWindow(player, modalWindowId, buttonId, choiceId)
	if not TaskSystem or modalWindowId ~= TaskSystem.config.modalId then
		return true
	end

	local btns = TaskSystem.config.buttons
	if buttonId == btns.close or not choiceId or choiceId <= 0 then
		return true
	end

	local task = TaskSystem.getTaskById(choiceId)
	if not task then
		return true
	end

	if buttonId == btns.select then
		local progress = TaskSystem.getProgress(player, task.id)
		local ok, err
		if progress >= task.required then
			ok, err = TaskSystem.claimTask(player, task.id)
		elseif progress >= 0 then
			player:sendTextMessage(
				MESSAGE_STATUS_CONSOLE_BLUE,
				string.format("[Task] '%s' em andamento: %d/%d (%d%%). Criaturas: %s.",
					task.name, progress, task.required, math.floor((progress / task.required) * 100), table.concat(task.creatures, ", ")
				)
			)
			ok = true
		else
			ok, err = TaskSystem.startTask(player, task.id)
		end
		if not ok and err then
			player:sendCancelMessage(err)
		end
	elseif buttonId == btns.boss then
		local ok, err = TaskSystem.summonBoss(player, task.id)
		if not ok and err then
			player:sendCancelMessage(err)
		end
	elseif buttonId == btns.cancel then
		local ok, err = TaskSystem.cancelTask(player, task.id)
		if not ok and err then
			player:sendCancelMessage(err)
		end
	end

	return true
end
