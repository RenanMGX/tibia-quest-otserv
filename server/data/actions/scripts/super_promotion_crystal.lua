function onUse(player, item, fromPosition, target, toPosition, isHotkey)
	if not SuperPromotions then
		return false
	end
	local aid = item and item:getActionId() or 0
	if aid == SuperPromotions.config.sealActionId and SuperPromotions.onUseSeal then
		return SuperPromotions.onUseSeal(player, item)
	end
	return SuperPromotions.onUseCrystal(player, item)
end
