local price_aol = 10000

function onSay(player, words, param)
	if player:removeMoney(price_aol) then
		player:getPosition():sendMagicEffect(CONST_ME_MAGIC_RED)
		player:addItem(2173, 1)
		player:sendTextMessage(MESSAGE_INFO_DESCR, "Você comprou um Amulet of Loss por 10.000 gold coins.")
	else
		player:getPosition():sendMagicEffect(CONST_ME_POFF)
		player:sendCancelMessage("Você precisa de 10.000 gold coins para comprar um Amulet of Loss.")
	end
	return false
end
