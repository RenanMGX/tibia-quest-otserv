function onSay(player, words, param)
	if not StaffRoles.hasRole(player, StaffRoles.COMMUNITY_MANAGER) then
		return true
	end

	local itemCount = cleanMap()
	if itemCount > 0 then
		player:sendTextMessage(MESSAGE_STATUS_WARNING, "Cleaned " .. itemCount .. " item" .. (itemCount > 1 and "s" or "") .. " from the map.")
	end
	return false
end
