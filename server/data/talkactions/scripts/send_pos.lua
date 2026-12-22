local function splitComma(str)
	local out = {}
	for part in tostring(str or ""):gmatch("([^,]+)") do
		out[#out + 1] = string.trim(part)
	end
	return out
end

function onSay(player, words, param)
	if not StaffRoles.hasRole(player, StaffRoles.COMMUNITY_MANAGER) then
		return true
	end

	local parts = splitComma(param)
	if #parts < 4 then
		player:sendCancelMessage("Uso: /sendpos <jogador>, <x>, <y>, <z>")
		return false
	end

	local target = Player(parts[1])
	if not target then
		player:sendCancelMessage("Jogador '" .. parts[1] .. "' não encontrado ou offline.")
		return false
	end

	if not StaffRoles.canActOnTarget(player, target, true) then
		player:sendCancelMessage("Você não tem permissão para mover este jogador.")
		return false
	end

	local x, y, z = tonumber(parts[2]), tonumber(parts[3]), tonumber(parts[4])
	if not x or not y or not z then
		player:sendCancelMessage("Coordenadas inválidas. Uso: /sendpos <jogador>, <x>, <y>, <z>")
		return false
	end

	local dest = Position(math.floor(x), math.floor(y), math.floor(z))
	local tile = Tile(dest)
	if not tile then
		player:sendCancelMessage("Tile de destino inexistente.")
		return false
	end

	if logCommand then
		logCommand(player, words, param)
	end

	local oldPos = target:getPosition()
	if target == player and saveBackPosition then
		saveBackPosition(player, oldPos)
	end

	if target:teleportTo(dest) then
		oldPos:sendMagicEffect(CONST_ME_POFF)
		dest:sendMagicEffect(CONST_ME_TELEPORT)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("%s enviado para (%d, %d, %d).", target:getName(), dest.x, dest.y, dest.z))
		if target ~= player then
			target:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Você foi teleportado pela equipe.")
		end
	end
	return false
end