local savingEvent = 0

function onSay(player, words, param)
	if not StaffRoles.hasRole(player, StaffRoles.COMMUNITY_MANAGER) then
		return true
	end

	if isNumber(param) then
		stopEvent(savingEvent)
		save(tonumber(param) * 60 * 1000)
	else
		saveServer()
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Server saved.")
	end
	return false
end

function save(delay)
	saveServer()
	if delay > 0 then
		savingEvent = addEvent(save, delay, delay)
	end
end
