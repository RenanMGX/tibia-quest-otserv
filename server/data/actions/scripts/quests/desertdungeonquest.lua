local config = {
	{fromPosition = Position(32677, 32089, 8), toPosition = Position(32671, 32071, 8), sacrificePosition = Position(32679, 32089, 8), sacrificeId = 2175, vocationId = 1},
	{fromPosition = Position(32669, 32089, 8), toPosition = Position(32673, 32071, 8), sacrificePosition = Position(32667, 32089, 8), sacrificeId = 2674, vocationId = 2},
	{fromPosition = Position(32673, 32085, 8), toPosition = Position(32670, 32071, 8), sacrificePosition = Position(32673, 32083, 8), sacrificeId = 2455, vocationId = 3},
	{fromPosition = Position(32673, 32093, 8), toPosition = Position(32672, 32071, 8), sacrificePosition = Position(32673, 32094, 8), sacrificeId = 2376, vocationId = 4}
}

local function tryDesertQuest(player, item, fromPosition, bypassConfirm)
	if not player or not item then return true end
	local position = player:getPosition()
	local occupied = {}
	local fullClassicMatch = true
	local missingSacrificeMsg = nil

	for i = 1, #config do
		local tile = Tile(config[i].fromPosition)
		local creature = tile and tile:getTopCreature()
		if creature and creature:isPlayer() then
			local sacTile = Tile(config[i].sacrificePosition)
			local sacrificeItem = sacTile and sacTile:getItemById(config[i].sacrificeId)
			local baseVoc = creature:getVocation():getBase():getId()
			if baseVoc ~= config[i].vocationId then
				fullClassicMatch = false
			end
			if not sacrificeItem then
				fullClassicMatch = false
				missingSacrificeMsg = creature:getName() .. " não colocou o item de sacrifício no altar."
			end
			occupied[#occupied + 1] = { player = creature, cfg = config[i], sacrificeItem = sacrificeItem }
		else
			fullClassicMatch = false
		end
	end

	if #occupied == 0 then
		player:sendCancelMessage("Fique sobre um dos pisos da Desert Quest para acionar a alavanca.")
		position:sendMagicEffect(CONST_ME_POFF)
		return true
	end

	-- Time completo com as 4 vocações + 4 sacrifícios: entra direto sem aviso
	if fullClassicMatch and #occupied == #config then
		for i = 1, #occupied do
			if occupied[i].sacrificeItem then
				occupied[i].sacrificeItem:remove()
			end
			occupied[i].player:getPosition():sendMagicEffect(CONST_ME_POFF)
			occupied[i].player:teleportTo(occupied[i].cfg.toPosition)
			occupied[i].cfg.toPosition:sendMagicEffect(CONST_ME_TELEPORT)
		end
		item:transform(item.itemid == 1945 and 1946 or 1945)
		return true
	end

	if #occupied == #config and missingSacrificeMsg then
		-- 4 jogadores presentes, porém falta sacrifício ou vocação não clássica -> permite por conta e risco com aviso
	end

	if not bypassConfirm and LeverConfirm then
		local leverPos = fromPosition
		return LeverConfirm.requestOrProceed(player, {
			questName = "The Desert Dungeon Quest (10k)",
			bossOrGoal = "4 Vocações / Câmara da Desert Quest",
			currentCount = #occupied,
			recommendedCount = #config,
			extraNote = missingSacrificeMsg and "Formação/sacrifício parcial detectado." or nil,
			refPos = leverPos,
			maxDist = 8,
			onExecute = function(cp)
				local t = Tile(leverPos)
				local curItem = t and (t:getItemById(1945) or t:getItemById(1946))
				if not curItem then return true end
				return tryDesertQuest(cp, curItem, leverPos, true)
			end
		})
	end

	for i = 1, #occupied do
		if occupied[i].sacrificeItem then
			occupied[i].sacrificeItem:remove()
		end
		occupied[i].player:getPosition():sendMagicEffect(CONST_ME_POFF)
		occupied[i].player:teleportTo(occupied[i].cfg.toPosition)
		occupied[i].cfg.toPosition:sendMagicEffect(CONST_ME_TELEPORT)
	end
	item:transform(item.itemid == 1945 and 1946 or 1945)
	return true
end

function onUse(player, item, fromPosition, target, toPosition, isHotkey)
	return tryDesertQuest(player, item, fromPosition, false)
end
