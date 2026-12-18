function onSay(player, words, param)
	if not StaffRoles.hasRole(player, StaffRoles.GAMEMASTER) then
		return true
	end

	local target = Player(param)
	if not target then
		player:sendCancelMessage("Player not found.")
		return false
	end

	if not StaffRoles.canActOnTarget(player, target, true) then
		player:sendCancelMessage("You can not get info about this player.")
		return false
	end

	local targetIp = target:getIp()
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Name: " .. target:getName())
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Role: " .. StaffRoles.getRoleName(target) .. " (Group " .. StaffRoles.getRole(target) .. ")")
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Access: " .. (target:getGroup():getAccess() and "1" or "0"))
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Level: " .. target:getLevel())
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Magic Level: " .. target:getMagicLevel())
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Speed: " .. target:getSpeed())
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Position: " .. string.format("(%0.5d / %0.5d / %0.3d)", target:getPosition().x, target:getPosition().y, target:getPosition().z))
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "IP: " .. Game.convertIpToString(targetIp))

	local players = {}
	for _, targetPlayer in ipairs(Game.getPlayers()) do
		if targetPlayer:getIp() == targetIp and targetPlayer ~= target then
			players[#players + 1] = targetPlayer:getName() .. " [" .. targetPlayer:getLevel() .. "]"
		end
	end

	if #players > 0 then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Other players on same IP: " .. table.concat(players, ", ") .. ".")
	end
	return false
end
