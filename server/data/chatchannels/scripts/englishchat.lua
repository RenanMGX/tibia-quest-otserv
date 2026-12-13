function onSpeak(player, type, message)
	local role = StaffRoles and StaffRoles.getRole(player) or player:getGroup():getId()
	if player:getLevel() < 50 and role < 4 then
		player:sendCancelMessage("You may not speak into general chat channels until you are on level 50.")
		return false
	end

	if type == TALKTYPE_CHANNEL_Y then
		if role >= 4 then
			type = TALKTYPE_CHANNEL_O
		end
	elseif type == TALKTYPE_CHANNEL_O then
		if role < 4 then
			type = TALKTYPE_CHANNEL_Y
		end
	elseif type == TALKTYPE_CHANNEL_R1 then
		if role < 4 and not getPlayerFlagValue(player, PlayerFlag_CanTalkRedChannel) then
			type = TALKTYPE_CHANNEL_Y
		end
	end
	return type
end
