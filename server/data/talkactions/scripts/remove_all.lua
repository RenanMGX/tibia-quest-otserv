local function clearTileItems(tile, onlyMovable)
	local items = tile:getItems()
	if not items then
		return 0
	end
	local ground = tile:getGround()
	local removed = 0
	for _, item in ipairs(items) do
		if item and item ~= ground then
			if (not onlyMovable) or item:isMovable() then
				if item:remove() then
					removed = removed + 1
				end
			end
		end
	end
	return removed
end

function onSay(player, words, param)
	if not StaffRoles.hasRole(player, StaffRoles.GOD) then
		return true
	end

	local cleanParam = string.trim(param or "")
	local removed = 0

	if cleanParam == "" then
		local pos = player:getPosition()
		pos:getNextPosition(player:getDirection())
		local tile = Tile(pos)
		if not tile then
			player:sendCancelMessage("Tile à frente não encontrado.")
			return false
		end

		if logCommand then
			logCommand(player, words, param)
		end

		removed = clearTileItems(tile, false)
		pos:sendMagicEffect(CONST_ME_MAGIC_RED)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("[RemoveAll] %d item(ns) removido(s) do tile à sua frente.", removed))
		return false
	end

	local radius = tonumber(cleanParam)
	if not radius or math.floor(radius) < 1 or math.floor(radius) > 5 then
		player:sendCancelMessage("Uso: /removeall (limpa o tile à frente) ou /removeall <raio 1..5> (limpa itens móveis na área).")
		return false
	end

	radius = math.floor(radius)
	if logCommand then
		logCommand(player, words, param)
	end

	local center = player:getPosition()
	for dx = -radius, radius do
		for dy = -radius, radius do
			local pos = Position(center.x + dx, center.y + dy, center.z)
			local tile = Tile(pos)
			if tile then
				removed = removed + clearTileItems(tile, true)
			end
		end
	end

	center:sendMagicEffect(CONST_ME_MAGIC_RED)
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("[RemoveAll] %d item(ns) móvel(is) removido(s) em raio %d.", removed, radius))
	return false
end