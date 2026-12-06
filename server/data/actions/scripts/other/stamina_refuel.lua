local stamina_full = 42 * 60 -- config. 42 = horas

function onUse(player, item, fromPosition, target, toPosition, isHotkey)
	if player:getStamina() >= stamina_full then
		player:sendCancelMessage("Sua stamina já está cheia.")
		return true
	end

	player:setStamina(stamina_full)
	player:getPosition():sendMagicEffect(CONST_ME_MAGIC_GREEN)
	player:sendTextMessage(MESSAGE_INFO_DESCR, "Sua stamina foi restaurada para 42 horas!")
	item:remove(1)
	return true
end
