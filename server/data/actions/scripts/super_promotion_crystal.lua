function onUse(player, item, fromPosition, target, toPosition, isHotkey)
	if not SuperPromotions then
		return false
	end
	local aid = item and item:getActionId() or 0
	if aid == SuperPromotions.config.sealActionId and SuperPromotions.onUseSeal then
		return SuperPromotions.onUseSeal(player, item)
	elseif aid == SuperPromotions.config.tier2CatalystActionId and SuperPromotions.onUseTier2Catalyst then
		return SuperPromotions.onUseTier2Catalyst(player, item)
	elseif aid == SuperPromotions.config.tier2CoreActionId and SuperPromotions.onUseTier2Core then
		return SuperPromotions.onUseTier2Core(player, item)
	elseif aid == SuperPromotions.config.tier3CatalystActionId and SuperPromotions.onUseTier3Catalyst then
		return SuperPromotions.onUseTier3Catalyst(player, item)
	elseif aid == SuperPromotions.config.tier3CoreActionId and SuperPromotions.onUseTier3Core then
		return SuperPromotions.onUseTier3Core(player, item)
	end
	return SuperPromotions.onUseCrystal(player, item)
end
