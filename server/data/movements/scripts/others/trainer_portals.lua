-- Teleportes de entrada/saída dos Trainers (Main vs. Rookgaard isolada)
-- Codificação obrigatória: ISO-8859-1

function onStepIn(creature, item, position, fromPosition)
	local player = creature:getPlayer()
	if not player then
		return true
	end

	local actionId = item:getActionId()

	if actionId == TrainerPortals.ROOK_ENTER_ACTION_ID then
		if not TrainerPortals.isRookVocation(player) and not TrainerPortals.isStaff(player) then
			player:teleportTo(fromPosition)
			fromPosition:sendMagicEffect(CONST_ME_POFF)
			player:sendCancelMessage("Este portal de treino é exclusivo para personagens de Rookgaard.")
			return true
		end

		local dest = TrainerPortals.ROOK_ROOM.destPos
		player:teleportTo(dest)
		dest:sendMagicEffect(CONST_ME_TELEPORT)
		return true
	end

	if actionId == TrainerPortals.ROOK_EXIT_ACTION_ID then
		local dest = TrainerPortals.ROOK_PORTAL.returnPos
		player:teleportTo(dest)
		dest:sendMagicEffect(CONST_ME_TELEPORT)
		return true
	end

	if actionId == TrainerPortals.ENTER_ACTION_ID then
		if TrainerPortals.isRookVocation(player) and not TrainerPortals.isStaff(player) then
			player:teleportTo(fromPosition)
			fromPosition:sendMagicEffect(CONST_ME_POFF)
			player:sendCancelMessage("Personagens de Rookgaard devem usar o portal de treino exclusivo de Rookgaard.")
			return true
		end

		local cityId = TrainerPortals.getCityIdByPos(position)
		if cityId then
			player:setStorageValue(TrainerPortals.STORAGE_RETURN_CITY, cityId)
		end

		player:teleportTo(TrainerPortals.TRAINER_DEST)
		TrainerPortals.TRAINER_DEST:sendMagicEffect(CONST_ME_TELEPORT)
		return true
	end

	if actionId == TrainerPortals.EXIT_ACTION_ID then
		local dest = nil
		if TrainerPortals.isRookVocation(player) then
			dest = TrainerPortals.ROOK_PORTAL.returnPos
		else
			local cityId = player:getStorageValue(TrainerPortals.STORAGE_RETURN_CITY)
			if cityId >= 1 and TrainerPortals.CITIES[cityId] then
				dest = TrainerPortals.CITIES[cityId].returnPos
			end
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
