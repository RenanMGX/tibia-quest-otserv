function onUse(player, item, fromPosition, target, toPosition, isHotkey)
	local timer = player:getStorageValue(Storage.HeartOfDestruction.WorldDevourerTimer)
	if timer <= os.time() then
		player:sendCancelMessage("You do not have an active World Devourer cooldown to reset.")
		return true
	end

	player:setStorageValue(Storage.HeartOfDestruction.WorldDevourerTimer, -1)
	item:transform(26343) -- burnt out devourer core
	player:getPosition():sendMagicEffect(CONST_ME_ENERGYAREA)
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "The Devourer Core discharges its energy, resetting your World Devourer cooldown.")
	return true
end
