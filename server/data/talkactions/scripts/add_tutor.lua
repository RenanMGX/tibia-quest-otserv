function onSay(player, words, param)
	if not StaffRoles.hasRole(player, StaffRoles.SENIOR_TUTOR) then
		return true
	end

	local target = Player(param)
	if target == nil then
		player:sendCancelMessage("A player with that name is not online.")
		return false
	end

	if StaffRoles.getRole(target) ~= StaffRoles.PLAYER then
		player:sendCancelMessage("You can only promote a normal Player to Tutor.")
		return false
	end

	local ok, err = StaffRoles.setCharacterRoleByName(target:getName(), StaffRoles.TUTOR)
	if not ok then
		player:sendCancelMessage(err or "Could not promote player.")
		return false
	end

	target:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You have been promoted to Tutor by " .. player:getName() .. ".")
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You have promoted " .. target:getName() .. " to Tutor.")
	return false
end
