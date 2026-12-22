-- Lote 4: Rotten Blood & Primal Ordeal Actions

local function samePos(a, b)
	return a.x == b.x and a.y == b.y and a.z == b.z
end

function onUse(player, item, fromPosition, target, toPosition, isHotkey)
	local aid = item:getActionId()
	local iid = item:getId()
	local pos = item:getPosition()

	-- Boss Levers (59911..59917)
	if Lote4.BOSS_LEVERS[aid] then
		return Lote4.useBossLever(player, aid)
	end

	-- Rotten Blood Shrines & Hub Entrances (aid 59903)
	if aid == 59903 then
		local access = player:getStorageValue(Storage.RottenBlood.Access)
		if access < 5 then
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Speak to A Bloodshade inside the Rotten Blood hub about the {quest} before entering the shrines.")
			return true
		end
		for _, ent in ipairs(Lote4.RB_ENTRANCES) do
			if samePos(pos, ent.pos) then
				player:teleportTo(ent.dest)
				ent.dest:sendMagicEffect(CONST_ME_TELEPORT)
				return true
			end
		end
		return true
	end

	-- Bakragore Entrance Check (aid 59904)
	if aid == 59904 then
		if player:getLevel() < 250 then
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You need at least level 250 to enter.")
			return true
		end
		local missing = {}
		if player:getStorageValue(Storage.RottenBlood.MurcionKilled) < 1 then table.insert(missing, "Murcion") end
		if player:getStorageValue(Storage.RottenBlood.ChagorzKilled) < 1 then table.insert(missing, "Chagorz") end
		if player:getStorageValue(Storage.RottenBlood.IchgahalKilled) < 1 then table.insert(missing, "Ichgahal") end
		if player:getStorageValue(Storage.RottenBlood.VemiathKilled) < 1 then table.insert(missing, "Vemiath") end
		if #missing > 0 then
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You still need to defeat: " .. table.concat(missing, ", ") .. ".")
			return true
		end
		local taints = math.max(0, player:getStorageValue(Storage.RottenBlood.Taints))
		if taints < 4 then
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("You need 4 Rotten Blood taints (currently %d) to face Bakragore.", taints))
			return true
		end
		local dest = Position(33071, 32403, 15)
		player:teleportTo(dest)
		dest:sendMagicEffect(CONST_ME_TELEPORT)
		return true
	end

	-- Gnomprona Ore Wagons (aid 59906)
	if aid == 59906 then
		for _, cart in ipairs(Lote4.GNOMPRONA_CARTS) do
			if samePos(pos, cart.pos) then
				player:teleportTo(cart.dest)
				cart.dest:sendMagicEffect(CONST_ME_TELEPORT)
				return true
			end
		end
		return true
	end

	-- Bag You Covet -> random Sanguine (10% Grand Sanguine)
	if iid == Lote4.BAG_YOU_COVET then
		local pool = (math.random(100) <= 10) and Lote4.GRAND_SANGUINE_ITEMS or Lote4.SANGUINE_ITEMS
		local rw = pool[math.random(#pool)]
		item:remove(1)
		player:addItem(rw.id, 1, true)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You opened the Bag You Covet and found a " .. rw.name .. "!")
		player:getPosition():sendMagicEffect(CONST_ME_GIFT_WRAPS)
		return true
	end

	-- Primal Bag -> random Primal item
	if iid == Lote4.PRIMAL_BAG then
		local rw = Lote4.PRIMAL_ITEMS[math.random(#Lote4.PRIMAL_ITEMS)]
		item:remove(1)
		player:addItem(rw.id, 1, true)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You opened the Primal Bag and found a " .. rw.name .. "!")
		player:getPosition():sendMagicEffect(CONST_ME_GIFT_WRAPS)
		return true
	end

	-- Sacrificial Plate (39169): alternativa sem 5kk gp (20x Demonic Essence)
	if iid == Lote4.SACRIFICIAL_PLATE then
		if player:getStorageValue(Storage.RottenBlood.Access) >= 4 then
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Your sacrifice has already been accepted. Step into the blood portal to the west!")
			return true
		end
		if player:getLevel() < 250 then
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You need at least level 250 to perform the Rotten Blood sacrifice.")
			return true
		end
		if player:removeItem(6500, 20) then
			player:setStorageValue(Storage.RottenBlood.Access, 4)
			pos:sendMagicEffect(CONST_ME_DRAWBLOOD)
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You offer 20 demonic essences upon the sacrificial plate! The Rotten Blood portal to the west is now unlocked.")
		else
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Bring 20 demonic essences to offer on this sacrificial plate, or speak to Bloodshade Sacrifice ({quest} -> {detour}) to pay 5,000,000 gold.")
		end
		return true
	end

	return false
end
