function onCastSpell(creature, variant)
	local player = creature:getPlayer()
	if not player then return false end
	return MonkSystem.setVirtue(player, MonkSystem.VIRTUES.HARMONY)
end
