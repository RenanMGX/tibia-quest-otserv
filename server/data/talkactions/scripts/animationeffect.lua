function onSay(player, words, param)
	if not StaffRoles.hasRole(player, StaffRoles.GOD) then
		return true
	end

	local effect = tonumber(string.trim(param or ""))
	if not effect then
		player:sendCancelMessage("Uso: /x <id do distance effect>")
		return false
	end

	effect = math.floor(effect)
	if not Game.hasDistanceEffect(effect) then
		player:sendCancelMessage("Distance effect " .. effect .. " não existe.")
		return false
	end

	if logCommand then
		logCommand(player, words, param)
	end

	local position = player:getPosition()
	local toLow = {z = position.z, x = position.x - 7}
	local toHigh = {z = position.z, x = position.x + 7}
	for i = -5, 5 do
		toLow.y = position.y + i
		toHigh.y = toLow.y
		position:sendDistanceEffect(toLow, effect)
		position:sendDistanceEffect(toHigh, effect)
	end

	toLow.y = position.y - 5
	toHigh.y = position.y + 5
	for i = -6, 6 do
		toLow.x = position.x + i
		toHigh.x = toLow.x
		position:sendDistanceEffect(toLow, effect)
		position:sendDistanceEffect(toHigh, effect)
	end
	return false
end