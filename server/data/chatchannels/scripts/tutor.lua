function canJoin(player)
	local role = StaffRoles and StaffRoles.getRole(player) or player:getGroup():getId()
	return role >= 2
end

function onSpeak(player, type, message)
	local role = StaffRoles and StaffRoles.getRole(player) or player:getGroup():getId()
	if type == TALKTYPE_CHANNEL_Y then
		if role >= 3 then
			type = TALKTYPE_CHANNEL_O
		end
	elseif type == TALKTYPE_CHANNEL_O then
		if role < 3 then
			type = TALKTYPE_CHANNEL_Y
		end
	elseif type == TALKTYPE_CHANNEL_R1 then
		if role < 4 and not getPlayerFlagValue(player, PlayerFlag_CanTalkRedChannel) then
			type = (role >= 3) and TALKTYPE_CHANNEL_O or TALKTYPE_CHANNEL_Y
		end
	end
	return type
end
