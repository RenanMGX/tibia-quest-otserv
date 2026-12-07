function onUse(player, item, fromPosition, target, toPosition, isHotkey)
	local flag = captureTheFlag.getFlag(item)
	if not flag then
		return true
	end

	local info = captureTheFlag.players[player:getName()]
	if not info then
		return true
	end

	if info.team ~= flag.team then
		flag:remove()
		flag:setHolder(player)
		info.flag = flag

		for name in pairs(captureTheFlag.players) do
			local participant = Player(name)
			if participant then
				participant:sendTextMessage(MESSAGE_STATUS_CONSOLE_BLUE, info.name .. ' capturou a bandeira para o Time ' .. (info.team == 1 and 'A (Vermelho)' or 'B (Azul)') .. '!')
			end
		end
	end
	return true
end
