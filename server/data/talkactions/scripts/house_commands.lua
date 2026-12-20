function onSay(player, words, param)
	local cmd = words:lower()
	if cmd == "!aletasio" then
		HouseHelper.openGuestList(player)
	elseif cmd == "!aletasom" then
		HouseHelper.openSubownerList(player)
	elseif cmd == "!aletagrav" then
		HouseHelper.openDoorList(player)
	elseif cmd == "!alanasio" then
		HouseHelper.kickPlayer(player, param)
	else
		HouseHelper.showHouseInfo(player)
	end
	return false
end
