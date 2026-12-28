function onStepIn(creature, item, position, fromPosition)
	if not creature or creature:isMonster() then
		return true
	end

	local aid = item:getActionId()
	local godBypass = StaffRoles and StaffRoles.isGodBypass and StaffRoles.isGodBypass(creature)
	if aid == 36568 then
		if fromPosition.y <= 32691 then
			if godBypass or creature:getStorageValue(Storage.TheOrderOfTheCobra.FireWall) >= 1 then
				creature:teleportTo(Position(position.x, position.y + 2, position.z))
			else
				creature:teleportTo(fromPosition)
			end
		elseif fromPosition.y >= 32693 then
			creature:teleportTo(Position(position.x, position.y - 2, position.z))
		elseif fromPosition.x <= 33385 then
			if godBypass or creature:getStorageValue(Storage.TheOrderOfTheCobra.CustodianKilled) >= 1 then
				creature:setStorageValue(Storage.TheOrderOfTheCobra.FireWall, 1)
				creature:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You pass the fire without taking any damage. It's now or never...")
				creature:teleportTo(Position(position.x + 2, position.y, position.z))
			else
				creature:teleportTo(fromPosition)
			end
		elseif fromPosition.x >= 33387 then
			creature:teleportTo(Position(position.x - 2, position.y, position.z))
		end
		creature:getPosition():sendMagicEffect(CONST_ME_HITBYFIRE)
		return true
	elseif aid == 59605 then
		local dest = Position(32371, 32497, 7)
		creature:teleportTo(dest)
		dest:sendMagicEffect(CONST_ME_POFF)
		return true
	elseif item:getId() == CobraBastion.FOG_ID then
		if not godBypass and creature:getStorageValue(Storage.TheOrderOfTheCobra.CustodianKilled) < 1 then
			creature:teleportTo(Position(33401, 32658, 3))
			creature:sendTextMessage(MESSAGE_EVENT_ADVANCE, "With the power of the dark Custodian still holding sway, the fog is keeping you from entering Quaid's den.")
		end
		return true
	end

	return true
end
