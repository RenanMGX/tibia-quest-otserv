local function splitComma(str)
	local out = {}
	for part in tostring(str or ""):gmatch("([^,]+)") do
		out[#out + 1] = string.trim(part)
	end
	return out
end

function onSay(player, words, param)
	if not StaffRoles.hasRole(player, StaffRoles.GAMEMASTER) then
		return true
	end

	local parts = splitComma(param)
	if #parts < 2 then
		player:sendCancelMessage("Uso: /warn <jogador>, <motivo>")
		return false
	end

	local target = Player(parts[1])
	if not target then
		player:sendCancelMessage("Jogador '" .. parts[1] .. "' não encontrado ou offline.")
		return false
	end

	if not StaffRoles.canActOnTarget(player, target, false) then
		player:sendCancelMessage("Você não pode advertir este jogador.")
		return false
	end

	local reason = table.concat(parts, ", ", 2)
	if logCommand then
		logCommand(player, words, param)
	end

	target:popupFYI("[AVISO OFICIAL DA EQUIPE]\n\n" .. reason .. "\n\nPor: " .. player:getName())
	target:sendTextMessage(MESSAGE_STATUS_WARNING, "[Aviso Staff] " .. reason)
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("Aviso oficial enviado para %s.", target:getName()))
	return false
end