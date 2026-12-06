function onStepIn(creature, item, position, fromPosition)
	if not creature or not creature:isPlayer() then
		return false
	end

	if not LastManStanding or not LastManStanding.join(creature) then
		creature:teleportTo(fromPosition)
		return false
	end
	return true
end
