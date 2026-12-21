-- Lote 4: Rotten Blood & Primal Ordeal Movements

local function samePos(a, b)
	return a.x == b.x and a.y == b.y and a.z == b.z
end

function onStepIn(creature, item, position, fromPosition)
	local player = creature:getPlayer()
	if not player then
		return true
	end
	local aid = item:getActionId()

	-- Rotten Blood Entrance (aid 59901)
	if aid == 59901 then
		if player:getLevel() < 250 then
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You need at least level 250 to enter Rotten Blood.")
			player:teleportTo(fromPosition, true)
			return false
		end
		if player:getStorageValue(Storage.RottenBlood.Access) < 4 then
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Speak to A Bloodshade outside and complete the sacrifice ({detour}) before stepping into the blood!")
			player:teleportTo(Position(32955, 32398, 9), true)
			return false
		end
		local dest = Position(34070, 31975, 14)
		player:teleportTo(dest)
		dest:sendMagicEffect(CONST_ME_TELEPORT)
		return true
	end

	-- Rotten Blood Leave (aid 59902)
	if aid == 59902 then
		local dest = Position(32955, 32398, 9)
		player:teleportTo(dest)
		dest:sendMagicEffect(CONST_ME_TELEPORT)
		return true
	end

	-- Gnomprona Teleports (aid 59905)
	if aid == 59905 then
		for _, tp in ipairs(Lote4.GNOMPRONA_TPS) do
			if samePos(position, tp.pos) then
				if tp.storage and player:getStorageValue(tp.storage) < 1 then
					player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Defeat Magma Bubble first to unlock this portal to The Primal Menace.")
					player:teleportTo(fromPosition, true)
					return false
				end
				player:teleportTo(tp.dest)
				tp.dest:sendMagicEffect(CONST_ME_TELEPORT)
				return true
			end
		end
		return true
	end

	return true
end
