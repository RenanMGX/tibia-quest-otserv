function onModalWindow(player, modalWindowId, buttonId, choiceId)
	if not EventShop or modalWindowId ~= EventShop.config.modalId then
		return true
	end

	if buttonId == EventShop.config.buttons.buy then
		local ok, err = EventShop.buyItem(player, choiceId)
		if not ok and err then
			player:sendCancelMessage(err)
		end
	end
	return true
end
