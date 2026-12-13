function onStepIn(creature, item, position, fromPosition)
	local player = creature:getPlayer()
	if not player then
		return true
	end

	local actionId = item:getActionId()
	if actionId == TrainerPortals.ENTER_ACTION_ID then
		local cityId = TrainerPortals.getCityIdByPos(position)
		if cityId then
			player:setStorageValue(TrainerPortals.STORAGE_RETURN_CITY, cityId)
		end

		player:teleportTo(TrainerPortals.TRAINER_DEST)
		TrainerPortals.TRAINER_DEST:sendMagicEffect(CONST_ME_TELEPORT)
		return true
	end

	if actionId == TrainerPortals.EXIT_ACTION_ID then
		local cityId = player:getStorageValue(TrainerPortals.STORAGE_RETURN_CITY)
		local dest = nil
		if cityId >= 1 and TrainerPortals.CITIES[cityId] then
			dest = TrainerPortals.CITIES[cityId].returnPos
		end

		player:setStorageValue(TrainerPortals.STORAGE_RETURN_CITY, -1)

		if not dest then
			dest = player:getTown():getTemplePosition()
		end

		player:teleportTo(dest)
		dest:sendMagicEffect(CONST_ME_TELEPORT)
		return true
	end

	return true
end
