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
		player:sendCancelMessage("Uso: /forgetspell <jogador>, <nome da magia>")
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

	local spellName = parts[2]
	if logCommand then
		logCommand(player, words, param)
	end

	if target:forgetSpell(spellName) then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("%s esqueceu a magia '%s'.", target:getName(), spellName))
	else
		player:sendCancelMessage("Não foi possível remover a magia '" .. spellName .. "'.")
	end
	return false
end