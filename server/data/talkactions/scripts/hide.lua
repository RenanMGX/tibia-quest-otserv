function onSay(player, words, param)
	if not StaffRoles.hasRole(player, StaffRoles.COMMUNITY_MANAGER) then
		return true
	end

	player:setHiddenHealth(not player:isHealthHidden())
	return false
end
