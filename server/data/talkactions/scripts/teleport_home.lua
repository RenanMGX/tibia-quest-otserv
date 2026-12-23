function onSay(player, words, param)
	if not player:getGroup():getAccess() then
		return true
	end

	if saveBackPosition then
		saveBackPosition(player)
	end
	player:teleportTo(player:getTown():getTemplePosition())
	return false
end
