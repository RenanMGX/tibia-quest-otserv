-- Lote 3: Eldritch & Naga Actions

function onUse(player, item, fromPosition, target, toPosition, isHotkey)
	local aid = item:getActionId()
	local iid = item:getId()

	if Lote3.BOSS_LEVERS[aid] then
		return Lote3.useBossLever(player, aid)
	end

	-- Eldritch Casket (37481)
	if iid == Lote3.ELDRITCH_CASKET then
		local rw = Lote3.ELDRITCH_ITEMS[math.random(#Lote3.ELDRITCH_ITEMS)]
		item:remove(1)
		player:addItem(rw.id, 1, true)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You opened the Eldritch Casket and found a " .. rw.name .. "!")
		player:getPosition():sendMagicEffect(CONST_ME_GIFT_WRAPS)
		return true
	end

	return false
end
