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
	if #parts < 2 then
		player:sendCancelMessage("Uso: /removelevel <jogador>, <quantidade>")
		return false
	end

	local target = Player(parts[1])
	if not target then
		player:sendCancelMessage("Jogador '" .. parts[1] .. "' não encontrado ou offline.")
		return false
	end

	local amount = tonumber(parts[2] or "")
	if not amount or math.floor(amount) <= 0 then
		player:sendCancelMessage("Informe uma quantidade numérica positiva de níveis.")
		return false
	end

	if not StaffRoles.canActOnTarget(player, target, true) then
		player:sendCancelMessage("Você não tem permissão para alterar este jogador.")
		return false
	end

	amount = math.min(500, math.floor(amount))
	local curLevel = target:getLevel()
	local newLevel = math.max(1, curLevel - amount)

	if logCommand then
		logCommand(player, words, param)
	end

	setExactLevel(target, newLevel)
	target:getPosition():sendMagicEffect(CONST_ME_POFF)
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("Nível de %s alterado de %d para %d.", target:getName(), curLevel, target:getLevel()))
	if target ~= player then
		target:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("[Staff] Seu nível foi ajustado para %d.", target:getLevel()))
	end
	return false
end