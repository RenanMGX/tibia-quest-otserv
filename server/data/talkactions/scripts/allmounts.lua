function onSay(player, words, param)
	if not StaffRoles.hasRole(player, StaffRoles.GOD) then
		return true
	end

	local targetName = string.trim(param or "")
	local target = targetName ~= "" and Player(targetName) or player
	if not target then
		player:sendCancelMessage("Jogador '" .. targetName .. "' não encontrado ou offline.")
		return false
	end

	if not StaffRoles.canActOnTarget(player, target, true) then
		player:sendCancelMessage("Você não tem permissão para alterar este jogador.")
		return false
	end

	logCommand(player, words, param)
	for i = 1, 90 do
		target:addMount(i)
	end

	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Todas as montarias (1-90) foram liberadas para " .. target:getName() .. ".")
	if target ~= player then
		target:sendTextMessage(MESSAGE_EVENT_ADVANCE, "[Staff] Todas as montarias foram liberadas no seu personagem.")
	end
	return false
end
