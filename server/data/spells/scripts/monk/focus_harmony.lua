function onCastSpell(creature, variant)
	local player = creature:getPlayer()
	if not player then return false end
	local n = MonkSystem.addHarmony(player, 3)
	player:getPosition():sendMagicEffect(CONST_ME_WHITE_ENERGY_SPARK or 230)
	player:sendTextMessage(MESSAGE_STATUS_SMALL, string.format("Harmonia focada: %d/5.", n))
	return true
end
