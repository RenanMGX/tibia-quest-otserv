function onSay(player, words, param)
	local storage = 456112
	if not StaffRoles.hasRole(player, StaffRoles.TUTOR) then
		return true
	end

	if words == "/mute2" then
		local mute = param:split(",")
		if mute[1] == nil or string.trim(mute[1]) == "" then
			player:sendCancelMessage("Invalid player specified.")
			return false
		end
		local time = tonumber(mute[2] and string.trim(mute[2]) or "")
		if not time or time <= 0 then
			player:sendCancelMessage("Invalid time specified.")
			return false
		end

		local target = Player(string.trim(mute[1]))
		if target == nil then
			player:sendCancelMessage("A player with that name is not online.")
			return false
		end

		if not StaffRoles.canActOnTarget(player, target, false) or target:hasFlag(PlayerFlag_CannotBeMuted) then
			player:sendCancelMessage("You cannot mute this player.")
			return false
		end

		local condition = Condition(CONDITION_MUTED)
		condition:setParameter(CONDITION_PARAM_TICKS, time * 60 * 1000)
		target:addCondition(condition)
		target:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You have been muted by " .. player:getName() .. " for " .. time .. " minutes.")
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You muted " .. target:getName() .. " for " .. time .. " minutes.")
		target:setStorageValue(storage, 1)
		return false
	end

	if words == "/unmute2" then
		local remove = Player(string.trim(param))
		if remove == nil then
			player:sendCancelMessage("A player with that name is not online.")
			return false
		end

		if not StaffRoles.canActOnTarget(player, remove, false) then
			player:sendCancelMessage("You cannot unmute this player.")
			return false
		end

		if remove:getStorageValue(storage) == 1 or remove:getCondition(CONDITION_MUTED) then
			remove:removeCondition(CONDITION_MUTED)
			remove:setStorageValue(storage, -1)
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You have unmuted " .. remove:getName() .. ".")
			remove:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You have been unmuted by " .. player:getName() .. ".")
		else
			player:sendCancelMessage("Player " .. remove:getName() .. " is not muted.")
		end
	end

	return false
end
