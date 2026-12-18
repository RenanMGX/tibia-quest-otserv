function canJoin(player)
	local role = StaffRoles and StaffRoles.getRole(player) or player:getGroup():getId()
	return player:getVocation():getId() == VOCATION_NONE or role >= 3
end

local CHANNEL_ADVERTISING_ROOK = 6

local muted = Condition(CONDITION_CHANNELMUTEDTICKS, CONDITIONID_DEFAULT)
muted:setParameter(CONDITION_PARAM_SUBID, CHANNEL_ADVERTISING_ROOK)
muted:setParameter(CONDITION_PARAM_TICKS, 120000)

function onSpeak(player, type, message)
	local role = StaffRoles and StaffRoles.getRole(player) or player:getGroup():getId()
	if role >= 4 then
		if type == TALKTYPE_CHANNEL_Y then
			return TALKTYPE_CHANNEL_O
		end
		return true
	end

	if player:getLevel() <= 3 then
		player:sendCancelMessage("You may not speak into channels until you are on level 4.")
		return false
	end

	if player:getCondition(CONDITION_CHANNELMUTEDTICKS, CONDITIONID_DEFAULT, CHANNEL_ADVERTISING_ROOK) then
		player:sendCancelMessage("You may only place one offer in two minutes.")
		return false
	end
	player:addCondition(muted)

	if type == TALKTYPE_CHANNEL_O then
		type = TALKTYPE_CHANNEL_Y
	elseif type == TALKTYPE_CHANNEL_R1 then
		if not getPlayerFlagValue(player, PlayerFlag_CanTalkRedChannel) then
			type = TALKTYPE_CHANNEL_Y
		end
	end
	return type
end
