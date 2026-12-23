local function splitComma(str)
	local out = {}
	for part in tostring(str or ""):gmatch("([^,]+)") do
		out[#out + 1] = string.trim(part)
	end
	return out
end

function onSay(player, words, param)
	if not StaffRoles.hasRole(player, StaffRoles.GOD) then
		return true
	end

	local parts = splitComma(param)
	if #parts < 2 then
		player:sendCancelMessage("Uso: /setglobal <key>, <valor>")
		return false
	end

	local key = tonumber(parts[1]) or parts[1]
	local val = tonumber(parts[2]) or parts[2]

	if logCommand then
		logCommand(player, words, param)
	end

	Game.setStorageValue(key, val)
	player:sendTextMessage(MESSAGE_STATUS_CONSOLE_BLUE, string.format("[GlobalStorage] %s = %s", tostring(key), tostring(val)))
	return false
end