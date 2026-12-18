function onExtendedOpcode(player, opcode, buffer)
	if not SuperPromotions or not SuperPromotions.config then
		return true
	end
	if opcode == SuperPromotions.config.affinityHudOpcode and SuperPromotions.onHudExtendedOpcode then
		return SuperPromotions.onHudExtendedOpcode(player, opcode, buffer)
	end
	return true
end
