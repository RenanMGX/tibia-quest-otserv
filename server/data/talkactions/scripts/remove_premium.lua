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
		player:sendCancelMessage("Uso: /removepremium <jogador>, <dias>")
		return false
	end

	local target = Player(parts[1])
	if not target then
		player:sendCancelMessage("Jogador '" .. parts[1] .. "' não encontrado ou offline.")
		return false
	end

	local days = tonumber(parts[2] or "")
	if not days or math.floor(days) <= 0 then
		player:sendCancelMessage("Informe uma quantidade positiva de dias.")
		return false
	end

	if not StaffRoles.canActOnTarget(player, target, true) then
		player:sendCancelMessage("Você não tem permissão para alterar este jogador.")
		return false
	end

	days = math.min(3650, math.floor(days))

	if logCommand then
		logCommand(player, words, param)
	end

	target:removePremiumDays(days)
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("Removidos até %d dia(s) de Premium de %s (Total: %d).", days, target:getName(), target:getPremiumDays()))
	return false
end