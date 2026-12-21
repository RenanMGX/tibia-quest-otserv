function onUse(player, item, fromPosition, target, toPosition, isHotkey)
	if not player then
		return true
	end

	local now = os.time()
	if player:getStorageValue(45598) >= now then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You already got your reward.")
		return true
	end

	player:addItem(25172, 5) -- 5 silver tokens
	player:setStorageValue(45598, now + 332 * 3600)
	player:setStorageValue(54982, -1)
	player:setStorageValue(54983, -1)
	player:setStorageValue(54984, -1)
	player:setStorageValue(54985, -1)
	player:setStorageValue(54986, -1)
	player:setStorageValue(54987, -1)
	player:setStorageValue(54988, 1)

	if player:getStorageValue(45599) <= 0 then
		player:addItem(2160, 10)
		player:addItem(25393, 4)
		player:addItem(25387, 4)
		player:addItem(25431, 1)
		player:addOutfit(845)
		player:addOutfit(846)
		player:setStorageValue(45599, 1)
	end

	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Congratulations, you got your reward.")
	return true
end
