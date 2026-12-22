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
		player:sendCancelMessage("Uso: /addbless <jogador> [, id 1..8|all]")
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

	local which = parts[2] and parts[2]:lower() or "all"
	local blessIds = {}
	if which == "all" or which == "todas" then
		for i = 2, 8 do
			blessIds[#blessIds + 1] = i
		end
		blessIds[#blessIds + 1] = 1
	else
		local bid = tonumber(which)
		if not bid or bid < 1 or bid > 8 then
			player:sendCancelMessage("ID de bless inválido. Use 1..8 ou 'all'.")
			return false
		end
		blessIds[1] = math.floor(bid)
	end

	if logCommand then
		logCommand(player, words, param)
	end

	for i = 1, #blessIds do
		local bid = blessIds[i]
		if not target:hasBlessing(bid) then
			target:addBlessing(bid, 1)
		end
	end
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("Blessings (%s) aplicadas para %s.", which, target:getName()))
	return false
end