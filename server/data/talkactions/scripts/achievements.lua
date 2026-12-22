-- /addach jogador, id|nome|all  e  /removeach jogador, id|nome|all
function onSay(player, words, param)
	if not player:getGroup():getAccess() then
		return true
	end

	if not StaffRoles.hasRole(player, StaffRoles.GOD) then
		return false
	end

	if logCommand then
		logCommand(player, words, param)
	end

	local p = param:split(",")
	local targetName = p[1] and p[1]:trim() or ""
	local action = p[2] and p[2]:trim() or ""

	if targetName == "" or action == "" then
		player:sendCancelMessage("Uso: " .. words .. " jogador, id|nome|all.")
		return false
	end

	local target = Player(targetName)
	if not target then
		player:sendCancelMessage("Jogador não encontrado ou offline.")
		return false
	end

	if words == "/addach" then
		if action:lower() == "all" then
			target:addAllAchievements(true)
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Todos os achievements foram concedidos para " .. target:getName() .. ".")
			return false
		end

		local ach = tonumber(action) or action
		target:addAchievement(ach, true)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("Achievement '%s' concedido para %s.", tostring(ach), target:getName()))
		return false
	end

	if words == "/removeach" then
		if action:lower() == "all" then
			target:removeAllAchievements()
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Todos os achievements foram removidos de " .. target:getName() .. ".")
			return false
		end

		local ach = tonumber(action) or action
		target:removeAchievement(ach)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("Achievement '%s' removido de %s.", tostring(ach), target:getName()))
		return false
	end

	return false
end
