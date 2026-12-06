dofile('data/lib/ZE_config.lua')

local zeArenaFromPos = Position(32442, 32522, 7)
local zeArenaToPos = Position(32457, 32538, 7)

local function clearZumbis()
	for x = zeArenaFromPos.x, zeArenaToPos.x do
		for y = zeArenaFromPos.y, zeArenaToPos.y do
			local tile = Tile(x, y, zeArenaFromPos.z)
			if tile then
				local creatures = tile:getCreatures()
				if creatures then
					for i = 1, #creatures do
						local c = creatures[i]
						if c and c:isMonster() and c:getName() == "Zumbi" then
							c:remove()
						end
					end
				end
			end
		end
	end
end

local function leaveZombieEvent(player, announceWin)
	player:unregisterEvent("ZumbiDeath")
	player:unregisterEvent("ZumbiLogout")
	player:setStorageValue(357812, 0)
	player:addHealth(player:getMaxHealth())
	player:addMana(player:getMaxMana())
	player:removeCondition(CONDITION_INFIGHT)
	player:teleportTo(player:getTown():getTemplePosition())

	if announceWin then
		player:say("ZUMBI EVENT WIN!", TALKTYPE_MONSTER_SAY)
		Game.broadcastMessage("[Zombie Event] " .. player:getName() .. " venceu o Zombie Event!", MESSAGE_STATUS_WARNING)
		player:sendTextMessage(MESSAGE_STATUS_WARNING, ZE.reward[3])
		player:addItem(ZE.reward[1], ZE.reward[2])
	end
end

function onPrepareDeath(player, killer)
	if not player or not player:isPlayer() then
		return true
	end
	if player:getStorageValue(357812) ~= 1 then
		return true
	end

	local remaining = math.max(0, Game.getStorageValue(ZE.storage) or 0)
	if remaining <= 1 then
		Game.setStorageValue(ZE.storage, 0)
		clearZumbis()
		leaveZombieEvent(player, true)
	else
		Game.setStorageValue(ZE.storage, remaining - 1)
		if killer and killer:isMonster() then
			killer:say("DEAD!", TALKTYPE_MONSTER_SAY)
		end
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "[Zombie Event] Você foi eliminado pelos zumbis (sem perda de level, skills ou itens).")
		leaveZombieEvent(player, false)
	end

	return false
end

function onLogout(player)
	if player and player:getStorageValue(357812) == 1 then
		local remaining = math.max(0, Game.getStorageValue(ZE.storage) or 0)
		Game.setStorageValue(ZE.storage, math.max(0, remaining - 1))
		player:setStorageValue(357812, 0)
		player:unregisterEvent("ZumbiDeath")
		player:unregisterEvent("ZumbiLogout")
		if remaining - 1 <= 0 then
			clearZumbis()
		end
	end
	return true
end
