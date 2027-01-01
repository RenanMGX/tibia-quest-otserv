function onLogin(player)
	if PerfDiag then
		PerfDiag.ensureHeartbeat()
	end
	return true
end

function onLogout(player)
	if PerfDiag then
		PerfDiag.onLogout(player)
	end
	return true
end

function onExtendedOpcode(player, opcode, buffer)
	if PerfDiag and opcode == PerfDiag.OPCODE then
		return PerfDiag.handleExtendedOpcode(player, opcode, buffer)
	end
	return true
end
