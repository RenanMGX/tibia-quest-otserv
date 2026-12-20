function onCastSpell(player, variant)
	return HouseHelper.kickPlayer(player, variant:getString())
end
