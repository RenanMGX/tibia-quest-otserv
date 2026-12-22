function onSay(player, words, param)
	if not StaffRoles.hasRole(player, StaffRoles.GOD) then
		return true
	end

	local effect = tonumber(string.trim(param or ""))
	if not effect then
		player:sendCancelMessage("Uso: /z <id do magic effect>")
		return false
	end

	effect = math.floor(effect)
	if not Game.hasEffect(effect) then
		player:sendCancelMessage("Magic effect " .. effect .. " não existe.")
		return false
	end

	if logCommand then
		logCommand(player, words, param)
	end

	player:getPosition():sendMagicEffect(effect)
	return false
end