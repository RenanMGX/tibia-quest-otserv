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
	if #parts < 2 then
		player:sendCancelMessage("Uso: /removeoutfit <jogador>, <lookType>")
		return false
	end

	local target = Player(parts[1])
	if not target then
		player:sendCancelMessage("Jogador '" .. parts[1] .. "' não encontrado ou offline.")
		return false
	end

	if not StaffRoles.canActOnTarget(player, target, true) then
		player:sendCancelMessage("Você não tem permissão para alterar este jogador.")
		return false
	end

	local lookType = tonumber(parts[2] or "")
	if not lookType or lookType <= 0 then
		player:sendCancelMessage("Informe um lookType numérico válido (> 0).")
		return false
	end

	lookType = math.floor(lookType)

	if logCommand then
		logCommand(player, words, param)
	end

	target:removeOutfit(lookType)
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("Outfit %d removido de %s.", lookType, target:getName()))
	return false
end