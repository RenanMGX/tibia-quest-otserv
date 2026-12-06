function onSay(player, words, param)
	if EventShop then
		EventShop.openWindow(player)
	end
	return false
end
