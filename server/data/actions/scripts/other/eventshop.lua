function onUse(player, item, fromPosition, target, toPosition, isHotkey)
	if EventShop then
		EventShop.openWindow(player)
	end
	return true
end
