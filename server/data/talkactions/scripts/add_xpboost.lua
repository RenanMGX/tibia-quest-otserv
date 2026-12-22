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
		player:sendCancelMessage("Uso: /addxpboost <jogador>, <porcentagem> [, minutos]")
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

	local pct = tonumber(parts[2] or "")
	if not pct then
		player:sendCancelMessage("Informe a porcentagem do XP Boost. Uso: /addxpboost <jogador>, <porcentagem> [, minutos].")
		return false
	end

	local mins = tonumber(parts[3] or "") or 60
	pct = math.max(0, math.min(500, math.floor(pct)))
	mins = math.max(0, math.min(1440, math.floor(mins)))

	if logCommand then
		logCommand(player, words, param)
	end

	target:setStoreXpBoost(pct)
	target:setExpBoostStamina(pct > 0 and (mins * 60) or 0)
	target:getPosition():sendMagicEffect(CONST_ME_MAGIC_GREEN)
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("Store XP Boost de %s definido para +%d%% por %d min.", target:getName(), pct, mins))
	return false
end