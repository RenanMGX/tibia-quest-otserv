dofile('data/lib/ZE_config.lua')

zeArenaFromPosition = Position(31482, 32522, 7)
zeArenaToPosition = Position(31497, 32538, 7)

local function clearZumbis()
	for x = zeArenaFromPosition.x, zeArenaToPosition.x do
		for y = zeArenaFromPosition.y, zeArenaToPosition.y do
			local tile = Tile(x, y, zeArenaFromPosition.z)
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

local function ZE_Verifica()
	local tile = Tile(ZE.tpOpen)
	if tile then
		local item = tile:getItemById(1387)
		if item then
			item:remove()
			if (Game.getStorageValue(ZE.storage) or 0) <= 0 then
				Game.setStorageValue(ZE.storage, 0)
				Game.broadcastMessage("[Zombie Event] Evento cancelado por falta de participantes.", MESSAGE_STATUS_WARNING)
			else
				Game.broadcastMessage("[Zombie Event] O Zombie Event começou! Fuja dos zumbis!", MESSAGE_STATUS_WARNING)
				Game.createMonster("Zumbi", ZE.posEnterEvent, false, true)
			end
		else
			clearZumbis()
			Game.broadcastMessage("[Zombie Event] O portal foi aberto na Event Room (Templo de Thais) e fechará em " .. ZE.tpTimeOpen .. " minutos! Nível 100+.", MESSAGE_STATUS_WARNING)
			Game.setStorageValue(ZE.storage, 0)

			local teleport = Game.createItem(1387, 1, ZE.tpOpen)
			if teleport then
				teleport:setActionId(45110)
			end
		end
	end
end

local function warnEvents(i)
	local tile = Tile(ZE.tpOpen)
	if tile and tile:getItemById(1387) then
		Game.broadcastMessage("[Zombie Event] Portal aberto na Event Room (entrada pelo Templo de Thais)!", MESSAGE_STATUS_WARNING)
		if i > 1 then
			addEvent(warnEvents, 2 * 60 * 1000, i - 1)
		end
	end
end

local function SumonarZumbis(b)
	if (Game.getStorageValue(ZE.storage) or 0) <= 0 then
		clearZumbis()
		return
	end

	Game.createMonster("Zumbi", Position(
		math.random(zeArenaFromPosition.x, zeArenaToPosition.x),
		math.random(zeArenaFromPosition.y, zeArenaToPosition.y),
		math.random(zeArenaFromPosition.z, zeArenaToPosition.z)
	), false, true)

	if b > 1 then
		addEvent(SumonarZumbis, 60 * 1000, b - 1)
	end
end

function onTime(interval)
	local tile = Tile(ZE.tpOpen)
	if tile then
		local staleTp = tile:getItemById(1387)
		if staleTp then
			staleTp:remove()
		end
	end
	ZE_Verifica()
	addEvent(ZE_Verifica, ZE.tpTimeOpen * 60 * 1000)
	addEvent(warnEvents, 2 * 60 * 1000, 4)
	addEvent(SumonarZumbis, ZE.tpTimeOpen * 60 * 1000, 16)
	return true
end
