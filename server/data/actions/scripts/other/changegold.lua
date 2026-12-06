local config = {
	[ITEM_GOLD_COIN] = {changeTo = ITEM_PLATINUM_COIN},
	[ITEM_PLATINUM_COIN] = {changeBack = ITEM_GOLD_COIN, changeTo = ITEM_CRYSTAL_COIN},
	[ITEM_CRYSTAL_COIN] = {changeBack = ITEM_PLATINUM_COIN}
}

function onUse(player, item, fromPosition, itemEx, toPosition, isHotkey)
	if SystemToggles and not SystemToggles.isEnabled("coin_converter") then
		return false
	end

	local coin = config[item.itemid]
	if not coin then
		return false
	end

	if coin.changeTo and item.type == 100 then
		item:remove()
		player:addItem(coin.changeTo, 1)
	elseif coin.changeBack and item.type < 100 then
		if item.type > 1 then
			item:transform(item.itemid, item.type - 1)
		else
			item:remove()
		end
		player:addItem(coin.changeBack, 100)
	else
		return false
	end
	return true
end
