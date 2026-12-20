function onSay(player, words, param)
	local partnerName = HouseHelper.trimQuotes(param)
	if partnerName == "" then
		player:sendCancelMessage("Uso: !sellhouse <nome do comprador> (fique dentro da sua house próximo ao comprador).")
		return false
	end

	local tradePartner = Player(partnerName)
	if not tradePartner or tradePartner == player then
		player:sendCancelMessage("Comprador '" .. partnerName .. "' não encontrado ou offline.")
		return false
	end

	if not tradePartner:isPremium() then
		player:sendCancelMessage("O comprador precisa ter conta Premium para receber a house.")
		return false
	end

	local house = player:getTile() and player:getTile():getHouse() or nil
	if not house or house:getOwnerGuid() ~= player:getGuid() then
		player:sendCancelMessage("Você precisa estar dentro da sua própria house para iniciar a venda.")
		return false
	end

	local returnValue = house:startTrade(player, tradePartner)
	if returnValue ~= RETURNVALUE_NOERROR then
		player:sendCancelMessage(returnValue)
	else
		player:sendTextMessage(MESSAGE_INFO_DESCR, "Proposta de venda da house '" .. house:getName() .. "' enviada para " .. tradePartner:getName() .. ".")
	end
	return false
end
