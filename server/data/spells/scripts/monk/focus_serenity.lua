function onCastSpell(creature, variant)
	local player = creature:getPlayer()
	if not player then return false end
	MonkSystem.addHarmony(player, 5, true)
	MonkSystem.activateSerenity(player, 8)
	return true
end
