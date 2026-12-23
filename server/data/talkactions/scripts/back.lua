local BACK_X = 79095
local BACK_Y = 79096
local BACK_Z = 79097

function onSay(player, words, param)
	if not StaffRoles.hasRole(player, StaffRoles.GAMEMASTER) then
		return true
	end

	local x = player:getStorageValue(BACK_X)
	local y = player:getStorageValue(BACK_Y)
	local z = player:getStorageValue(BACK_Z)
	if x <= 0 or y <= 0 or z < 0 then
		player:sendCancelMessage("Você ainda não possui uma posição anterior registrada para retornar.")
		return false
	end

	local dest = Position(x, y, z)
	if not Tile(dest) then
		player:sendCancelMessage("A posição anterior salva (" .. x .. ", " .. y .. ", " .. z .. ") não é um tile válido.")
		return false
	end

	if logCommand then
		logCommand(player, words, param)
	end

	local current = player:getPosition()
	if saveBackPosition then
		saveBackPosition(player, current)
	else
		player:setStorageValue(BACK_X, current.x)
		player:setStorageValue(BACK_Y, current.y)
		player:setStorageValue(BACK_Z, current.z)
	end

	if player:teleportTo(dest, true) then
		if not player:isInGhostMode() then
			current:sendMagicEffect(CONST_ME_POFF)
			dest:sendMagicEffect(CONST_ME_TELEPORT)
		end
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("[Back] Retornado para (%d, %d, %d).", dest.x, dest.y, dest.z))
	else
		player:sendCancelMessage("Não foi possível retornar à posição anterior.")
	end
	return false
end