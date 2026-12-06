dofile('data/lib/ZE_config.lua')

function onStepIn(creature, item, position, fromPosition)
	local player = creature and creature:getPlayer() or nil
	if not player then
		return false
	end

	if player:getLevel() < 100 then
		player:teleportTo(Position(32477, 32473, 6))
		player:sendTextMessage(MESSAGE_INFO_DESCR, "Você precisa ser nível 100+ para entrar no Zombie Event.")
		return false
	end

	if player:getStorageValue(357812) == 1 then
		player:teleportTo(ZE.posEnterEvent)
		return true
	end

	player:sendTextMessage(MESSAGE_STATUS_WARNING, "[Zombie Event] Prepare-se! Fuja dos zumbis!")
	player:teleportTo(ZE.posEnterEvent)
	player:registerEvent("ZumbiDeath")
	player:registerEvent("ZumbiLogout")
	player:setStorageValue(357812, 1)

	local current = math.max(0, Game.getStorageValue(ZE.storage) or 0)
	Game.setStorageValue(ZE.storage, current + 1)
	return true
end
