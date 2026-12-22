local function formatGp(n)
	local val = math.floor(tonumber(n) or 0)
	return tostring(val):reverse():gsub("(%d%d%d)", "%1."):reverse():gsub("^%.", "")
end

local function getOwnerNameByGuid(guid)
	guid = tonumber(guid) or 0
	if guid <= 0 then
		return "Sem dono"
	end
	local res = db.storeQuery("SELECT `name` FROM `players` WHERE `id` = " .. guid .. " LIMIT 1;")
	if res == false then
		return "GUID #" .. guid
	end
	local name = result.getDataString(res, "name")
	result.free(res)
	return (name and name ~= "") and name or ("GUID #" .. guid)
end

function onSay(player, words, param)
	if not StaffRoles.hasRole(player, StaffRoles.GAMEMASTER) then
		return true
	end

	local cleanParam = string.trim(param or "")
	local house = nil
	if cleanParam ~= "" then
		local hid = tonumber(cleanParam)
		if hid then
			house = House(hid)
		else
			local lowerQ = cleanParam:lower()
			for _, h in ipairs(Game.getHouses()) do
				if h:getName():lower() == lowerQ or h:getName():lower():find(lowerQ, 1, true) then
					house = h
					break
				end
			end
		end
	else
		local pos = player:getPosition()
		local tile = Tile(pos)
		house = tile and tile:getHouse() or nil
		if not house then
			pos:getNextPosition(player:getDirection(), 1)
			tile = Tile(pos)
			house = tile and tile:getHouse() or nil
		end
	end

	if not house then
		player:sendCancelMessage("House não encontrada. Informe ID/nome ou fique em frente a uma house.")
		return false
	end

	if logCommand then
		logCommand(player, words, param)
	end

	local town = house:getTown()
	local ownerName = getOwnerNameByGuid(house:getOwnerGuid())
	local info = string.format(
		"=== House #%d ===\nNome: %s\nCidade: %s\nDono: %s\nAluguel: %s gp\nTiles: %d | Camas: %d | Portas: %d",
		house:getId(),
		house:getName(),
		town and town:getName() or "Desconhecida",
		ownerName,
		formatGp(house:getRent()),
		house:getTileCount(),
		house:getBedCount(),
		house:getDoorCount()
	)
	player:popupFYI(info)
	return false
end