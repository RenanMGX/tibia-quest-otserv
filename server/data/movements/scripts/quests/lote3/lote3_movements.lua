-- Lote 3: Eldritch & Naga Movements

local function samePos(a, b)
	return a.x == b.x and a.y == b.y and a.z == b.z
end

function onStepIn(creature, item, position, fromPosition)
	local player = creature:getPlayer()
	if not player then
		return true
	end
	local aid = item:getActionId()
	local iid = item:getId()

	-- WZ 7-9 Kazordoon Entrance (aid 59801)
	if aid == 59801 then
		local godBypass = StaffRoles and StaffRoles.isGodBypass and StaffRoles.isGodBypass(player)
		if not godBypass and player:getLevel() < 250 then
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You need level 250 to enter Warzone 7-9.")
			player:teleportTo(fromPosition, true)
			return false
		end
		for _, pair in ipairs(Lote3.WZ789_STEP) do
			if samePos(position, pair.from) then
				player:teleportTo(pair.to)
				pair.to:sendMagicEffect(CONST_ME_TELEPORT)
				return true
			end
		end
		return true
	end

	-- Naga Temple Ramp (aid 59802)
	if aid == 59802 then
		local dest = Position(33614, 32759, 8)
		player:teleportTo(dest, true)
		dest:sendMagicEffect(CONST_ME_TELEPORT)
		return true
	end

	-- WZ 8/9 Boss/Shortcut Teleports fallback (aid 59803)
	if aid == 59803 then
		local dest = Position(32663, 31820, 10)
		player:teleportTo(dest)
		dest:sendMagicEffect(CONST_ME_TELEPORT)
		return true
	end

	-- Timira Portals (itemid 37223)
	if iid == Lote3.TIMIRA_PORTAL_ID then
		for _, tp in ipairs(Lote3.TIMIRA_PORTALS) do
			if samePos(position, tp.from) then
				player:teleportTo(tp.to)
				position:sendMagicEffect(CONST_ME_TELEPORT)
				tp.to:sendMagicEffect(CONST_ME_TELEPORT)
				return true
			end
		end
	end

	return true
end
