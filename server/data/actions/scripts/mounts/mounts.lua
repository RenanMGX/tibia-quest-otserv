local MOUNT_ITEMS = {
	[24763] = { mountId = 87, mountName = "Rift Runner" },
	[26194] = { mountId = 94, mountName = "Sparkion" },
	[26340] = { mountId = 98, mountName = "Neon Sparkid" },
	[26341] = { mountId = 99, mountName = "Vortexion" }
}

function onUse(player, item, fromPosition, target, toPosition, isHotkey)
	if not player then
		return false
	end
	local cfg = MOUNT_ITEMS[item.itemid]
	if not cfg then
		return false
	end

	if player:hasMount(cfg.mountId) then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("Você já possui a montaria %s. O item não foi consumido.", cfg.mountName))
		player:getPosition():sendMagicEffect(CONST_ME_POFF)
		return true
	end

	if not item:remove(1) then
		player:sendCancelMessage("Não foi possível utilizar este item agora.")
		return true
	end

	player:addMount(cfg.mountId)
	player:getPosition():sendMagicEffect(CONST_ME_FIREWORK_YELLOW)
	player:getPosition():sendMagicEffect(CONST_ME_MAGIC_GREEN)
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("Você recebeu a permissão para cavalgar %s!", cfg.mountName))
	return true
end
