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
		player:sendCancelMessage("Uso: /setvocation <jogador>, <vocação ou ID>")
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

	local vocParam = tonumber(parts[2]) or parts[2]
	local voc = Vocation(vocParam)
	if not voc or voc:getName() == "" then
		player:sendCancelMessage("Vocação '" .. parts[2] .. "' inválida.")
		return false
	end

	if logCommand then
		logCommand(player, words, param)
	end

	target:setVocation(voc)
	target:getPosition():sendMagicEffect(CONST_ME_MAGIC_BLUE)
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("Vocação de %s alterada para %s (ID %d).", target:getName(), voc:getName(), voc:getId()))
	if target ~= player then
		target:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("[Staff] Sua vocação foi alterada para %s.", voc:getName()))
	end
	return false
end