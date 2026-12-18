function onSay(player, words, param)
	if not StaffRoles.hasRole(player, StaffRoles.COMMUNITY_MANAGER) then
		return true
	end

	local resultId = db.storeQuery("SELECT `name`, `group_id` FROM `players` WHERE `name` = " .. db.escapeString(param) .. " LIMIT 1;")
	if resultId == false then
		player:sendCancelMessage("A player with that name does not exist.")
		return false
	end

	local realName = result.getDataString(resultId, "name")
	local curGroup = result.getDataInt(resultId, "group_id")
	result.free(resultId)

	if curGroup ~= StaffRoles.SENIOR_TUTOR then
		player:sendCancelMessage("You can only demote a Senior Tutor to Player.")
		return false
	end

	StaffRoles.setCharacterRoleByName(realName, StaffRoles.PLAYER)
	local target = Player(realName)
	if target then
		target:setStorageValue(15956, -1)
		target:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Your Senior Tutor role has been removed by " .. player:getName() .. ".")
	end
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You have demoted " .. realName .. " to Player.")
	return false
end
