function onStepIn(creature, item, position, fromPosition)
	if not creature or not creature:isPlayer() then
		return false
	end

	if LastManStanding then
		LastManStanding.leave(creature, false)
	end
	return true
end
