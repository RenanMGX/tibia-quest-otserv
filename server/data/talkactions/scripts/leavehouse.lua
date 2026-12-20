function onSay(player, words, param)
	if player:isPzLocked() then
		player:sendCancelMessage("Você não pode abandonar a house enquanto estiver com PZ Lock.")
		return false
	end

	local position = player:getPosition()
	local tile = Tile(position)
	local house = tile and tile:getHouse() or nil
	if house == nil then
		player:sendCancelMessage("Você precisa estar dentro da house para abandoná-la.")
		position:sendMagicEffect(CONST_ME_POFF)
		return false
	end

	if house:getOwnerGuid() ~= player:getGuid() then
		player:sendCancelMessage("Você não é o dono desta house.")
		position:sendMagicEffect(CONST_ME_POFF)
		return false
	end

	local houseName = house:getName()
	house:setOwnerGuid(0)
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Você abandonou a house '" .. houseName .. "'. Seus itens foram enviados ao Inbox/Depot.")
	position:sendMagicEffect(CONST_ME_POFF)
	return false
end
