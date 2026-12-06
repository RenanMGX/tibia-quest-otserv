local cfg = RookgaardLegacy.oracleScroll

function onUse(player, item, fromPosition, target, toPosition, isHotkey)
	if item:getActionId() ~= cfg.actionId then
		return false
	end

	if player:getVocation():getId() ~= 0 then
		item:remove(1)
		player:sendCancelMessage("Este pergaminho só pode ser usado antes de escolher uma classe em Rookgaard.")
		return true
	end

	local dest = cfg.oracleFootPos
	if not Tile(dest) then
		dest = player:getClosestFreePosition(dest, false)
	end

	player:getPosition():sendMagicEffect(CONST_ME_TELEPORT)
	player:teleportTo(dest)
	player:getPosition():sendMagicEffect(CONST_ME_TELEPORT)
	item:remove(1)

	player:sendTextMessage(MESSAGE_EVENT_ADVANCE,
		"Você foi teleportado para o pé da estátua da The Oracle! Fale 'hi' para escolher sua classe e cidade.")
	return true
end
