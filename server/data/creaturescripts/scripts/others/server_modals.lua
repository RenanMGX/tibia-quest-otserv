function onExtendedOpcode(player, opcode, buffer)
	if ServerModals and opcode == ServerModals.opcode then
		ServerModals.handleExtendedOpcode(player, opcode, buffer)
	end
	return true
end

function onLogout(player)
	if ServerModals then
		ServerModals.onLogout(player)
	end
	return true
end
