local function splitComma(str)
	local out = {}
	for part in tostring(str or ""):gmatch("([^,]+)") do
		out[#out + 1] = string.trim(part)
	end
	return out
end

local function getExpForLevel(level)
	level = math.max(1, math.floor(level)) - 1
	return ((50 * level * level * level) - (150 * level * level) + (400 * level)) / 3
end

local function setExactLevel(target, targetLevel)
	targetLevel = math.max(1, math.min(2000, math.floor(targetLevel)))
	local currentLevel = target:getLevel()
	local targetExp = getExpForLevel(targetLevel)
	local currentExp = target:getExperience()
	if targetLevel > currentLevel then
		local diff = targetExp - currentExp
		if diff > 0 then
			target:addExperience(diff, false)
		end
	elseif targetLevel < currentLevel then
		local diff = currentExp - targetExp
		if diff > 0 then
			target:removeExperience(diff, false)
		end
	end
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
		player:sendCancelMessage(targetName and ("Jogador '" .. targetName .. "' não encontrado ou offline.") or "Uso: /addlevel <jogador>, <quantidade> (ou /addlevel <quantidade>).")
		return false
	end

	local amount = tonumber(valStr or "")
	if not amount or math.floor(amount) <= 0 then
		player:sendCancelMessage("Informe uma quantidade numérica positiva de níveis. Uso: /addlevel <jogador>, <quantidade>.")
		return false
	end

	if not StaffRoles.canActOnTarget(player, target, true) then
		player:sendCancelMessage("Você não tem permissão para alterar este jogador.")
		return false
	end

	amount = math.min(500, math.floor(amount))
	local curLevel = target:getLevel()
	local newLevel = math.min(2000, curLevel + amount)

	if logCommand then
		logCommand(player, words, param)
	end

	setExactLevel(target, newLevel)
	target:getPosition():sendMagicEffect(CONST_ME_FIREWORK_YELLOW)
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("Nível de %s alterado de %d para %d.", target:getName(), curLevel, target:getLevel()))
	if target ~= player then
		target:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("[Staff] Seu nível foi ajustado para %d.", target:getLevel()))
	end
	return false
end