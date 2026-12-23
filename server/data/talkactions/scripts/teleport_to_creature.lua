function onSay(player, words, param)
	if not player:getGroup():getAccess() then
		return true
	end

	local target = Creature(param)
	if target == nil then
		player:sendCancelMessage("Creature not found.")
		return false
	end

	if saveBackPosition then
		saveBackPosition(player)
	end
	player:teleportTo(target:getPosition())
	return false
end
