-- Helper unificado para comandos e spells de Houses
HouseHelper = HouseHelper or {}

function HouseHelper.trimQuotes(raw)
	local text = string.trim(tostring(raw or ""))
	if text:sub(1, 1) == '"' then
		text = text:sub(2)
	end
	if text:sub(-1) == '"' then
		text = text:sub(1, -2)
	end
	return string.trim(text)
end

function HouseHelper.formatNumber(n)
	local val = math.floor(tonumber(n) or 0)
	local neg = val < 0
	if neg then val = -val end
	local str = tostring(val):reverse():gsub("(%d%d%d)", "%1."):reverse():gsub("^%.", "")
	return neg and ("-" .. str) or str
end

function HouseHelper.getOwnerName(ownerGuid)
	ownerGuid = tonumber(ownerGuid) or 0
	if ownerGuid <= 0 then
		return nil
	end
	local online = Player(ownerGuid)
	if online then
		return online:getName()
	end
	local name = getPlayerNameById and getPlayerNameById(ownerGuid) or nil
	if name and name ~= "" then
		return name
	end
	return "Jogador #" .. tostring(ownerGuid)
end

function HouseHelper.getPaidUntil(houseId)
	local res = db.storeQuery("SELECT `paid` FROM `houses` WHERE `id` = " .. tonumber(houseId) .. " LIMIT 1;")
	if res == false then
		return 0
	end
	local paid = result.getDataInt(res, "paid")
	result.free(res)
	return paid
end

function HouseHelper.getFacingPosition(player)
	local pos = player:getPosition()
	pos:getNextPosition(player:getDirection())
	return pos
end

function HouseHelper.getCurrentOrFacingHouse(player)
	local tile = player:getTile()
	local house = tile and tile:getHouse() or nil
	if house then
		return house, player:getPosition(), true
	end
	local frontPos = HouseHelper.getFacingPosition(player)
	local frontTile = Tile(frontPos)
	local frontHouse = frontTile and frontTile:getHouse() or nil
	if frontHouse then
		return frontHouse, frontPos, false
	end
	return nil, frontPos, false
end

function HouseHelper.openGuestList(player)
	local house = player:getTile() and player:getTile():getHouse() or nil
	if not house then
		player:sendCancelMessage("Você precisa estar dentro da house para editar a lista de convidados (aleta sio).")
		player:getPosition():sendMagicEffect(CONST_ME_POFF)
		return false
	end
	if not house:canEditAccessList(GUEST_LIST, player) then
		player:sendCancelMessage("Você não tem permissão para editar a lista de convidados desta house.")
		player:getPosition():sendMagicEffect(CONST_ME_POFF)
		return false
	end
	player:setEditHouse(house, GUEST_LIST)
	player:sendHouseWindow(house, GUEST_LIST)
	return true
end

function HouseHelper.openSubownerList(player)
	local house = player:getTile() and player:getTile():getHouse() or nil
	if not house then
		player:sendCancelMessage("Você precisa estar dentro da house para editar a lista de sub-donos (aleta som).")
		player:getPosition():sendMagicEffect(CONST_ME_POFF)
		return false
	end
	if not house:canEditAccessList(SUBOWNER_LIST, player) then
		player:sendCancelMessage("Apenas o dono da house pode editar a lista de sub-donos (aleta som).")
		player:getPosition():sendMagicEffect(CONST_ME_POFF)
		return false
	end
	player:setEditHouse(house, SUBOWNER_LIST)
	player:sendHouseWindow(house, SUBOWNER_LIST)
	return true
end

function HouseHelper.openDoorList(player, explicitPos)
	local checkPos = explicitPos
	if not checkPos or checkPos.x == 0 then
		checkPos = HouseHelper.getFacingPosition(player)
	end

	local house = player:getTile() and player:getTile():getHouse() or nil
	if not house then
		local frontTile = Tile(checkPos)
		house = frontTile and frontTile:getHouse() or nil
	end

	if not house then
		player:sendCancelMessage("Entre na sua house ou fique de frente para a porta dela para usar aleta grav.")
		player:getPosition():sendMagicEffect(CONST_ME_POFF)
		return false
	end

	local doorId = house:getDoorIdByPosition(checkPos)
	if not doorId then
		local frontPos = HouseHelper.getFacingPosition(player)
		doorId = house:getDoorIdByPosition(frontPos)
	end

	if not doorId then
		player:sendCancelMessage("Fique exatamente de frente para uma porta da house para usar aleta grav.")
		player:getPosition():sendMagicEffect(CONST_ME_POFF)
		return false
	end

	if not house:canEditAccessList(doorId, player) then
		player:sendCancelMessage("Apenas o dono da house pode editar permissões de portas (aleta grav).")
		player:getPosition():sendMagicEffect(CONST_ME_POFF)
		return false
	end

	player:setEditHouse(house, doorId)
	player:sendHouseWindow(house, doorId)
	return true
end

local function findPlayerInHouseByPrefix(house, queryLower)
	local matched = nil
	local tiles = house:getTiles()
	if not tiles then
		return nil
	end
	for i = 1, #tiles do
		local creatures = tiles[i]:getCreatures()
		if creatures then
			for j = 1, #creatures do
				local p = creatures[j]:getPlayer()
				if p and p:getName():lower():find(queryLower, 1, true) == 1 then
					if matched then
						return nil
					end
					matched = p
				end
			end
		end
	end
	return matched
end

function HouseHelper.kickPlayer(player, rawParam)
	local targetName = HouseHelper.trimQuotes(rawParam)
	local targetPlayer

	if targetName == "" then
		targetPlayer = player
	else
		targetPlayer = Player(targetName)
		if not targetPlayer then
			local curHouse = player:getTile() and player:getTile():getHouse() or nil
			if curHouse then
				targetPlayer = findPlayerInHouseByPrefix(curHouse, targetName:lower())
			end
		end
		if not targetPlayer then
			player:sendCancelMessage("Jogador '" .. targetName .. "' não encontrado ou offline.")
			player:getPosition():sendMagicEffect(CONST_ME_POFF)
			return false
		end
	end

	local house = targetPlayer:getTile() and targetPlayer:getTile():getHouse() or nil
	if not house then
		if targetPlayer == player then
			player:sendCancelMessage("Você não está dentro de nenhuma house.")
		else
			player:sendCancelMessage(targetPlayer:getName() .. " não está dentro de nenhuma house.")
		end
		player:getPosition():sendMagicEffect(CONST_ME_POFF)
		return false
	end

	if not house:kickPlayer(player, targetPlayer) then
		player:sendCancelMessage("Você não tem permissão para expulsar " .. targetPlayer:getName() .. " desta house.")
		player:getPosition():sendMagicEffect(CONST_ME_POFF)
		return false
	end

	if targetPlayer == player then
		player:sendTextMessage(MESSAGE_INFO_DESCR, "Você saiu da house '" .. house:getName() .. "'.")
	else
		player:sendTextMessage(MESSAGE_INFO_DESCR, targetPlayer:getName() .. " foi expulso da house '" .. house:getName() .. "'.")
		targetPlayer:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Você foi expulso da house '" .. house:getName() .. "' por " .. player:getName() .. ".")
	end
	return true
end

function HouseHelper.showHouseInfo(player)
	local targetHouse = select(1, HouseHelper.getCurrentOrFacingHouse(player))
	local ownHouse = player:getHouse()
	local housePrice = configManager.getNumber(configKeys.HOUSE_PRICE)
	local rentPeriod = configManager.getString(configKeys.HOUSE_RENT_PERIOD) or "never"

	local lines = {}
	local displayHouse = targetHouse or ownHouse

	if displayHouse then
		local tilesCount = displayHouse:getTileCount()
		local buyPrice = (housePrice > 0) and (tilesCount * housePrice) or 0
		local ownerGuid = displayHouse:getOwnerGuid()
		local ownerText = "Sem dono (Disponível para compra)"
		if ownerGuid > 0 then
			ownerText = HouseHelper.getOwnerName(ownerGuid)
			if ownerGuid == player:getGuid() then
				ownerText = ownerText .. " (Você)"
			end
		end
		local town = displayHouse:getTown()
		local townName = town and town:getName() or "Desconhecida"

		lines[#lines + 1] = "=== Informações da House ==="
		lines[#lines + 1] = "Nome: " .. displayHouse:getName() .. " (" .. townName .. ")"
		lines[#lines + 1] = "Dono: " .. ownerText
		lines[#lines + 1] = string.format("Tamanho: %d SQMs | Preço de compra: %s gp", tilesCount, HouseHelper.formatNumber(buyPrice))
		lines[#lines + 1] = string.format("Aluguel (%s): %s gp", rentPeriod, HouseHelper.formatNumber(displayHouse:getRent()))
		if ownerGuid == player:getGuid() then
			local paidUntil = HouseHelper.getPaidUntil(displayHouse:getId())
			lines[#lines + 1] = "Pago até: " .. (paidUntil > 0 and os.date("%d/%m/%Y %H:%M", paidUntil) or "Sem cobrança / Permanente")
		end
	else
		lines[#lines + 1] = "=== Sistema de Houses ==="
		lines[#lines + 1] = "Você ainda não possui uma house e não está diante de uma."
		lines[#lines + 1] = "Fique de frente para a porta de uma house livre e use !buyhouse."
	end

	lines[#lines + 1] = ""
	lines[#lines + 1] = "Comandos de House:"
	lines[#lines + 1] = "- !buyhouse : compra a house livre diante de você (usa mochila + banco)"
	lines[#lines + 1] = "- !sellhouse <nome> : inicia trade de venda da sua house"
	lines[#lines + 1] = "- !leavehouse : abandona sua house (itens vão para o Inbox/Depot)"
	lines[#lines + 1] = "- aleta sio (ou !aletasio) : edita lista de convidados"
	lines[#lines + 1] = "- aleta som (ou !aletasom) : edita lista de sub-donos"
	lines[#lines + 1] = "- aleta grav (ou !aletagrav) : edita permissão da porta à sua frente"
	lines[#lines + 1] = "- alana sio [nome] (ou !alanasio) : expulsa jogador ou a si mesmo"

	player:sendTextMessage(MESSAGE_STATUS_CONSOLE_BLUE, table.concat(lines, "\n"))
	return true
end
