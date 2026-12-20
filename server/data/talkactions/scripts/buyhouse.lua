local lvlToBuyHouse = tonumber(os.getenv("GAME_LEVEL_TO_BUY_HOUSE")) or 150

function onSay(player, words, param)
	local housePrice = configManager.getNumber(configKeys.HOUSE_PRICE)
	if housePrice < 0 then
		player:sendCancelMessage("A compra de houses está desativada no momento.")
		return false
	end

	if player:getLevel() < lvlToBuyHouse then
		player:sendCancelMessage(string.format("Você precisa ser nível %d+ para comprar uma house.", lvlToBuyHouse))
		return false
	end

	if not player:isPremium() then
		player:sendCancelMessage("Você precisa de uma conta Premium para comprar uma house.")
		return false
	end

	local position = HouseHelper.getFacingPosition(player)
	local tile = Tile(position)
	local house = tile and tile:getHouse() or nil
	if not house then
		player:sendCancelMessage("Fique de frente para a porta da house que deseja comprar.")
		return false
	end

	if house:getOwnerGuid() > 0 then
		player:sendCancelMessage("Esta house já pertence a " .. HouseHelper.getOwnerName(house:getOwnerGuid()) .. ".")
		return false
	end

	if player:getHouse() then
		player:sendCancelMessage("Você já é dono da house '" .. player:getHouse():getName() .. "'. Use !leavehouse ou !sellhouse antes.")
		return false
	end

	local sqmCount = house:getTileCount()
	local price = sqmCount * housePrice
	if not player:removeMoneyNpc(price) then
		player:sendCancelMessage(string.format(
			"Saldo insuficiente. Esta house (%d SQMs) custa %s gp (aceita mochila + banco).",
			sqmCount, HouseHelper.formatNumber(price)
		))
		return false
	end

	house:setOwnerGuid(player:getGuid())
	player:getPosition():sendMagicEffect(CONST_ME_FIREWORK_YELLOW)
	player:sendTextMessage(
		MESSAGE_EVENT_ADVANCE,
		string.format(
			"Você comprou '%s' (%d SQMs) por %s gp! Use !house para ver os comandos de gerenciamento.",
			house:getName(), sqmCount, HouseHelper.formatNumber(price)
		)
	)
	return false
end
