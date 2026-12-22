function onSay(player, words, param)
	if not StaffRoles.hasRole(player, StaffRoles.GOD) then
		return true
	end

	local cleanParam = string.trim(param or "")
	if cleanParam == "" then
		player:sendCancelMessage("Uso: /getglobal <key>")
		return false
	end

	local key = tonumber(cleanParam) or cleanParam
	local val = Game.getStorageValue(key)
	player:sendTextMessage(MESSAGE_STATUS_CONSOLE_BLUE, string.format("[GlobalStorage] %s = %s", tostring(key), tostring(val)))
	return false
end