function onExtendedOpcode(player, opcode, buffer)
	if not AutoLoot then
		return true
	end
	if opcode == AutoLoot.config.opcode then
		AutoLoot.handleExtendedOpcode(player, opcode, buffer)
	end
	return true
end
