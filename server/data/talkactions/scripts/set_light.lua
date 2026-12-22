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
	if #parts < 1 or parts[1] == "" then
		player:sendCancelMessage("Uso: /setlight [jogador], <nível 0..255> [, cor 0..255]")
		return false
	end

	local target = player
	local levelIdx = 1
	if not tonumber(parts[1]) then
		target = Player(parts[1])
		levelIdx = 2
	end

	if not target then
		player:sendCancelMessage("Jogador '" .. parts[1] .. "' não encontrado ou offline.")
		return false
	end

	if not StaffRoles.canActOnTarget(player, target, true) then
		player:sendCancelMessage("Você não tem permissão para alterar este jogador.")
		return false
	end

	local lightLevel = tonumber(parts[levelIdx] or "")
	if not lightLevel then
		player:sendCancelMessage("Informe o nível de luz (0..255). Uso: /setlight [jogador], <nível> [, cor].")
		return false
	end

	local lightColor = tonumber(parts[levelIdx + 1] or "") or 215
	lightLevel = math.max(0, math.min(255, math.floor(lightLevel)))
	lightColor = math.max(0, math.min(255, math.floor(lightColor)))

	if logCommand then
		logCommand(player, words, param)
	end

	target:setLight(lightColor, lightLevel)
	player:sendTextMessage(MESSAGE_STATUS_CONSOLE_BLUE, string.format("Luz de %s definida para nível %d, cor %d.", target:getName(), lightLevel, lightColor))
	return false
end