function onUse(player, item, fromPosition, target, toPosition, isHotkey)
	if not player then
		return false
	end

	-- Plague Mask (addon 2)
	if item.itemid == 13925 then
		if player:hasOutfit(430, 2) and player:hasOutfit(431, 2) then
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Você já possui a Plague Mask deste outfit. O item não foi consumido.")
			player:getPosition():sendMagicEffect(CONST_ME_POFF)
			return true
		end
		player:addOutfitAddon(430, 2)
		player:addOutfitAddon(431, 2)
		player:getPosition():sendMagicEffect(CONST_ME_MAGIC_GREEN)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Você desbloqueou a Plague Mask para o Afflicted outfit!")
		item:remove(1)

	-- Plague Bell (addon 1)
	elseif item.itemid == 13926 then
		if player:hasOutfit(430, 1) and player:hasOutfit(431, 1) then
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Você já possui o Plague Bell deste outfit. O item não foi consumido.")
			player:getPosition():sendMagicEffect(CONST_ME_POFF)
			return true
		end
		player:addOutfitAddon(430, 1)
		player:addOutfitAddon(431, 1)
		player:getPosition():sendMagicEffect(CONST_ME_MAGIC_GREEN)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Você desbloqueou o Plague Bell para o Afflicted outfit!")
		item:remove(1)
	end
	return true
end
