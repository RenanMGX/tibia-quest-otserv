function onSay(player, words, param)
	if not StaffRoles.hasRole(player, StaffRoles.GOD) then
		return true
	end

	local position = player:getPosition()
	position:getNextPosition(player:getDirection())

	local tile = position:getTile()
	if not tile then
		player:sendCancelMessage("Object not found.")
		return false
	end

	local thing = tile:getTopVisibleThing(player)
	if not thing then
		player:sendCancelMessage("Thing not found.")
		return false
	end

	if thing:isCreature() then
		local targetPlayer = thing:getPlayer()
		if targetPlayer and not StaffRoles.canActOnTarget(player, targetPlayer, false) then
			player:sendCancelMessage("You cannot remove this player.")
			return false
		end
		thing:remove()
	elseif thing:isItem() then
		if thing == tile:getGround() then
			player:sendCancelMessage("You may not remove a ground tile.")
			return false
		end
		thing:remove(tonumber(param) or -1)
	end

	position:sendMagicEffect(CONST_ME_MAGIC_RED)
	return false
end
