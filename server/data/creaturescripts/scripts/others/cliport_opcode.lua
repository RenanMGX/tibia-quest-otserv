local CLIPORT_OPCODE = 61
local CLIPORT_STORAGE = 79093
local CLIPORT_CLIENT_STORAGE = 79094

function onExtendedOpcode(player, opcode, buffer)
	if opcode ~= CLIPORT_OPCODE then
		return true
	end

	if not player or not StaffRoles or not StaffRoles.hasRole(player, StaffRoles.GAMEMASTER) then
		return true
	end

	local msg = string.trim(tostring(buffer or ""))
	if msg == "hello" then
		player:setStorageValue(CLIPORT_CLIENT_STORAGE, 1)
		local enabled = (player:getStorageValue(CLIPORT_STORAGE) == 1)
		player:sendExtendedOpcode(CLIPORT_OPCODE, enabled and "1" or "0")
		return true
	end

	if player:getStorageValue(CLIPORT_STORAGE) ~= 1 then
		return true
	end

	local xStr, yStr, zStr = msg:match("^(-?%d+),(-?%d+),(-?%d+)$")
	local x, y, z = tonumber(xStr), tonumber(yStr), tonumber(zStr)
	if not x or not y or not z then
		return true
	end

	local dest = Position(math.floor(x), math.floor(y), math.floor(z))
	local cur = player:getPosition()
	if math.abs(dest.x - cur.x) > 24 or math.abs(dest.y - cur.y) > 24 then
		return true
	end

	local tile = Tile(dest)
	if not tile then
		dest = player:getClosestFreePosition(dest, false)
		if dest.x == 0 or not Tile(dest) then
			player:sendCancelMessage("Tile de destino inválido.")
			return true
		end
	end

	player:setStorageValue(79095, cur.x)
	player:setStorageValue(79096, cur.y)
	player:setStorageValue(79097, cur.z)

	local ok = player:teleportTo(dest, true)
	if not ok then
		local freePos = player:getClosestFreePosition(dest, false)
		if freePos.x > 0 then
			dest = freePos
			ok = player:teleportTo(dest, true)
		end
	end

	if ok and not player:isInGhostMode() then
		cur:sendMagicEffect(CONST_ME_POFF)
		dest:sendMagicEffect(CONST_ME_TELEPORT)
	end
	return true
end