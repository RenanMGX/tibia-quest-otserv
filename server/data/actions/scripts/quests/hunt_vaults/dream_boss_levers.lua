-- Dream Courts Boss Levers (AIDs 45120 Dream Scar Daily, 45121 Nightmare Beast, 45122 Faceless Bane)

function onUse(player, item, fromPosition, target, toPosition, isHotkey)
	if not HuntVaults or not HuntVaults.useDreamBossLever then
		return false
	end
	return HuntVaults.useDreamBossLever(player, item:getActionId())
end
