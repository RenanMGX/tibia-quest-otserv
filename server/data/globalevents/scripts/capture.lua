local TP_Capture = Position(32473, 32471, 6)

function removeCaputaTp()
	local tile = Tile(TP_Capture)
	if not tile then
		return false
	end
	local tp = tile:getItemById(1387)
	if tp then
		tp:remove()
		TP_Capture:sendMagicEffect(CONST_ME_POFF)
	end
	return true
end

function onTime()
	captureTheFlag.close()
	captureTheFlag.start()
	addEvent(captureTheFlag.round, 10 * 60 * 1000)

	local tp = Game.createItem(1387, 1, TP_Capture)
	if tp then
		tp:setActionId(15153)
	end

	Game.broadcastMessage("[Capture The Flag] O portal abriu na Event Room (Templo de Thais) por 10 minutos! Nível 100+.", MESSAGE_STATUS_WARNING)
	addEvent(Game.broadcastMessage, 5 * 60 * 1000, "[Capture The Flag] Faltam 5 minutos para o início na Event Room (Templo de Thais)!", MESSAGE_STATUS_WARNING)
	addEvent(Game.broadcastMessage, 8 * 60 * 1000, "[Capture The Flag] Faltam 2 minutos para o fechamento do portal!", MESSAGE_STATUS_WARNING)
	addEvent(removeCaputaTp, 10 * 60 * 1000)
	return true
end
