function onUse(player, item, fromPosition, target, toPosition, isHotkey)
	if not SuperPromotions then
		return false
	end
	return SuperPromotions.onUseCrystal(player, item)
end
