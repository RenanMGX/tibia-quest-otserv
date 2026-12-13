function onSay(player, words, param)
	if not StaffRoles.hasRole(player, StaffRoles.COMMUNITY_MANAGER) then
		return true
	end

	local target = Player(param)
	if target == nil then
		player:sendCancelMessage("A player with that name is not online.")
		return false
	end

	if StaffRoles.getRole(target) ~= StaffRoles.TUTOR then
		player:sendCancelMessage("You can only promote a Tutor to Senior Tutor.")
		return false
	end

	local ok, err = StaffRoles.setCharacterRoleByName(target:getName(), StaffRoles.SENIOR_TUTOR)
	if not ok then
		player:sendCancelMessage(err or "Could not promote player.")
		return false
	end

	target:setStorageValue(15956, 1)
	target:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You have been promoted to Senior Tutor by " .. player:getName() .. ".")
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You have promoted " .. target:getName() .. " to Senior Tutor.")
	return false
end
