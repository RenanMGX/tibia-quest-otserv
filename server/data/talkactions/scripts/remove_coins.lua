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
		player:sendCancelMessage("Uso: /removecoins <jogador>, <quantidade>")
		return false
	end

	local target = Player(parts[1])
	if not target then
		player:sendCancelMessage("Jogador '" .. parts[1] .. "' não encontrado ou offline.")
		return false
	end

	local amount = tonumber(parts[2] or "")
	if not amount or math.floor(amount) <= 0 then
		player:sendCancelMessage("Informe uma quantidade positiva de Tibia Coins.")
		return false
	end

	if not StaffRoles.canActOnTarget(player, target, true) then
		player:sendCancelMessage("Você não tem permissão para alterar este jogador.")
		return false
	end

	amount = math.min(1000000, math.floor(amount))

	if logCommand then
		logCommand(player, words, param)
	end

	target:removeTibiaCoins(amount)
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("Removidos até %d Tibia Coins de %s (Saldo atual: %d).", amount, target:getName(), target:getTibiaCoins()))
	return false
end