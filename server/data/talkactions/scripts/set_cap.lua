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
	local target, valStr, targetName = nil, nil, nil
	if #parts >= 2 then
		target = Player(parts[1])
		valStr = parts[2]
		targetName = parts[1]
	elseif #parts == 1 and parts[1] ~= "" then
		target = player
		valStr = parts[1]
		targetName = player:getName()
	end

	if not target then
		player:sendCancelMessage(targetName and ("Jogador '" .. targetName .. "' não encontrado ou offline.") or "Uso: /setcap <jogador>, <capacidade_oz>")
		return false
	end

	local oz = tonumber(valStr or "")
	if not oz or oz < 0 then
		player:sendCancelMessage("Informe um valor de capacidade em oz (>= 0). Uso: /setcap <jogador>, <capacidade_oz>.")
		return false
	end

	if not StaffRoles.canActOnTarget(player, target, true) then
		player:sendCancelMessage("Você não tem permissão para alterar este jogador.")
		return false
	end

	oz = math.min(1000000, math.floor(oz))

	if logCommand then
		logCommand(player, words, param)
	end

	target:setCapacity(oz * 100)
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("Capacidade de %s definida para %d oz.", target:getName(), oz))
	return false
end