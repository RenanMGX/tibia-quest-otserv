local storages = {
	[17391] = 935481,
	[17392] = 935482,
	[17393] = 935483,
	[17394] = 935484,
	[17395] = 935485,
	[17396] = 935486
}

function onUse(player, item, fromPosition, target, toPosition, isHotkey)
	if not player then
		return true
	end

	local storage = storages[item:getActionId()] or 935481
	if player:getStorageValue(storage) >= 1 then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "The chest is empty.")
		return true
	end

	local tomeWeight = ItemType(26654):getWeight()
	if player:getFreeCapacity() < tomeWeight or not player:addItem(26654, 1, false) then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You have found a heavy old Tome, but you have no room to take it.")
		return true
	end

	player:setStorageValue(storage, 1)
	player:getPosition():sendMagicEffect(CONST_ME_MAGIC_GREEN)
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You have found a heavy old Tome.")
	return true
end
