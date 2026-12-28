function onUse(player, item, fromPosition, itemEx, toPosition, isHotkey)
	if not DollsRewards then
		return false
	end
	return DollsRewards.openAddonModal(player)
end
