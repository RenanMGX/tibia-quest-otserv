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
		player:sendCancelMessage(targetName and ("Jogador '" .. targetName .. "' não encontrado ou offline.") or "Uso: /addsoul [jogador], <quantidade>")
		return false
	end

	local amount = tonumber(valStr or "")
	if not amount or math.floor(amount) == 0 then
		player:sendCancelMessage("Informe uma quantidade válida de Soul Points. Uso: /addsoul [jogador], <quantidade>.")
		return false
	end

	if not StaffRoles.canActOnTarget(player, target, true) then
		player:sendCancelMessage("Você não tem permissão para alterar este jogador.")
		return false
	end

	amount = math.max(-200, math.min(200, math.floor(amount)))

	if logCommand then
		logCommand(player, words, param)
	end

	target:addSoul(amount)
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("Soul Points de %s ajustados (%+d). Atual: %d.", target:getName(), amount, target:getSoul()))
	return false
end