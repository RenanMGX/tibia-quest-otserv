function onSay(player, words, param)
	if not StaffRoles.hasRole(player, StaffRoles.GAMEMASTER) then
		return true
	end

	local target = Player(param)
	if target == nil then
		player:sendCancelMessage("Player not found.")
		return false
	end

	if not StaffRoles.canActOnTarget(player, target, false) then
		player:sendCancelMessage("You cannot kick this player.")
		return false
	end

	target:remove()
	return false
end
