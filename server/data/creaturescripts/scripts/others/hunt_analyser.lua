function onKill(player, target)
	if HuntAnalyser then
		HuntAnalyser.onKill(player, target)
	end
	return true
end

function onExtendedOpcode(player, opcode, buffer)
	if not HuntAnalyser then
		return true
	end
	if opcode == HuntAnalyser.config.opcode then
		HuntAnalyser.handleExtendedOpcode(player, opcode, buffer)
	end
	return true
end

function onLogout(player)
	if HuntAnalyser then
		HuntAnalyser.onLogout(player)
	end
	return true
end
