function onSay(player, words, param)
	if not StaffRoles.hasRole(player, StaffRoles.GOD) then
		return true
	end

	if logCommand then
		logCommand(player, words, param)
	end

	local beforeKb = collectgarbage("count")
	collectgarbage("collect")
	local afterKb = collectgarbage("count")
	local freedKb = math.max(0, beforeKb - afterKb)

	player:sendTextMessage(
		MESSAGE_STATUS_CONSOLE_BLUE,
		string.format(
			"[GC] Coleta de lixo Lua concluída: antes %.2f MB | depois %.2f MB | liberado %.2f KB.",
			beforeKb / 1024,
			afterKb / 1024,
			freedKb
		)
	)
	return false
end