function onSay(player, words, param)
	if not StaffRoles.hasRole(player, StaffRoles.GOD) then
		return true
	end

	local cleanParam = string.trim(param or "")
	local target = cleanParam ~= "" and Player(cleanParam) or player
	if not target then
		player:sendCancelMessage("Jogador '" .. cleanParam .. "' não encontrado ou offline.")
		return false
	end

	if not StaffRoles.canActOnTarget(player, target, true) then
		player:sendCancelMessage("Você não tem permissão para alterar este jogador.")
		return false
	end

	if logCommand then
		logCommand(player, words, param)
	end

	target:setSkull(SKULL_NONE)
	target:setSkullTime(0)
	target:getPosition():sendMagicEffect(CONST_ME_MAGIC_BLUE)
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Skull de " .. target:getName() .. " removida.")
	return false
end