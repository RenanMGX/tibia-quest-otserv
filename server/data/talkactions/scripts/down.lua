function onSay(player, words, param)
	if not player:getGroup():getAccess() then
		return true
	end

	local position = player:getPosition()
	if saveBackPosition then
		saveBackPosition(player, position)
	end
	position.z = position.z + 1
	player:teleportTo(position)
	return false
end
