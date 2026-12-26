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
	-- Quarta-feira (4) as 20:00 | Sabado (7) e Domingo (1) as 16:00
	local now = os.date("*t")
	local isWednesday20 = (now.wday == 4 and now.hour == 20)
	local isWeekend16 = ((now.wday == 7 or now.wday == 1) and now.hour == 16)
	if not isWednesday20 and not isWeekend16 then
		return true
	end

	captureTheFlag.close()
	captureTheFlag.start()
	addEvent(captureTheFlag.round, 10 * 60 * 1000)

	removeCaputaTp()
	local tp = Game.createItem(1387, 1, TP_Capture)
	if not tp then
		print("[Capture The Flag] Erro: nao foi possivel criar o portal na Event Room.")
		return true
	end
	tp:setActionId(15153)

	Game.broadcastMessage("[Capture The Flag] O portal abriu na Event Room (Templo de Thais) por 10 minutos! Nível 100+.", MESSAGE_STATUS_WARNING)
	addEvent(Game.broadcastMessage, 5 * 60 * 1000, "[Capture The Flag] Faltam 5 minutos para o início na Event Room (Templo de Thais)!", MESSAGE_STATUS_WARNING)
	addEvent(Game.broadcastMessage, 8 * 60 * 1000, "[Capture The Flag] Faltam 2 minutos para o fechamento do portal!", MESSAGE_STATUS_WARNING)
	addEvent(removeCaputaTp, 10 * 60 * 1000)
	return true
end
