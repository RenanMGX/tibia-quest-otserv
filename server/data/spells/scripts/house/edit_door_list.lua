function onCastSpell(player, variant)
	return HouseHelper.openDoorList(player, variant:getPosition())
end
