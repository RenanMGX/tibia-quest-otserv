function onSay(cid, words, param)
	local player = Player(cid)
	if not player or not StaffRoles.hasRole(player, StaffRoles.GOD_OWNER) then
		return true
	end

	_G.cid = cid
	_G.player = player

	function b(msg)
		return player:sendTextMessage(MESSAGE_STATUS_CONSOLE_BLUE, msg)
	end

	local f, err = loadstring(param)
	if f then
		local ret, runErr = pcall(f)
		if not ret then
			player:sendTextMessage(MESSAGE_STATUS_CONSOLE_BLUE, "Lua error:\n" .. tostring(runErr))
			return false
		end
	else
		player:sendTextMessage(MESSAGE_STATUS_CONSOLE_BLUE, "Lua error:\n" .. tostring(err))
		return false
	end
	return false
end
