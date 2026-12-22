local function splitComma(str)
	local out = {}
	for part in tostring(str or ""):gmatch("([^,]+)") do
		out[#out + 1] = string.trim(part)
	end
	return out
end

function onSay(player, words, param)
	if not StaffRoles.hasRole(player, StaffRoles.GOD) then
		return true
	end

	local parts = splitComma(param)
	local target = player
	local mins = 2520
	if #parts >= 2 then
		target = Player(parts[1])
		local parsed = tonumber(parts[2])
		if not parsed then
			player:sendCancelMessage("Minutos inválidos. Uso: /stamina [jogador], [minutos 0..2520]")
			return false
		end
		mins = parsed
	elseif #parts == 1 and parts[1] ~= "" then
		local num = tonumber(parts[1])
		if num then
			mins = num
		else
			target = Player(parts[1])
		end
	end

	if not target then
		player:sendCancelMessage("Jogador não encontrado ou offline. Uso: /stamina [jogador], [minutos 0..2520]")
		return false
	end

	if not StaffRoles.canActOnTarget(player, target, true) then
		player:sendCancelMessage("Você não tem permissão para alterar este jogador.")
		return false
	end

	mins = math.max(0, math.min(2520, math.floor(mins)))

	if logCommand then
		logCommand(player, words, param)
	end

	target:setStamina(mins)
	target:getPosition():sendMagicEffect(CONST_ME_MAGIC_GREEN)
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("Stamina de %s definida para %02d:%02d.", target:getName(), math.floor(mins / 60), mins % 60))
	return false
end