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
	local target = (parts[1] and parts[1] ~= "") and Player(parts[1]) or player
	if not target then
		player:sendCancelMessage("Jogador '" .. tostring(parts[1]) .. "' não encontrado ou offline.")
		return false
	end

	if not StaffRoles.canActOnTarget(player, target, true) then
		player:sendCancelMessage("Você não tem permissão para alterar este jogador.")
		return false
	end

	local newSex = target:getSex() == PLAYERSEX_FEMALE and PLAYERSEX_MALE or PLAYERSEX_FEMALE
	if parts[2] then
		local s = parts[2]:lower()
		if s == "male" or s == "m" or s == "1" or s == "masculino" then
			newSex = PLAYERSEX_MALE
		elseif s == "female" or s == "f" or s == "0" or s == "feminino" then
			newSex = PLAYERSEX_FEMALE
		else
			player:sendCancelMessage("Sexo inválido. Use male/female ou 1/0.")
			return false
		end
	end

	if logCommand then
		logCommand(player, words, param)
	end

	target:setSex(newSex)
	target:getPosition():sendMagicEffect(CONST_ME_MAGIC_BLUE)
	local sexLabel = newSex == PLAYERSEX_MALE and "Masculino" or "Feminino"
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("Sexo de %s alterado para %s.", target:getName(), sexLabel))
	return false
end