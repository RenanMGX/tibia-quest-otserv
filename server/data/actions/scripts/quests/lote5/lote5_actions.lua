local function samePos(a, b)
	return a.x == b.x and a.y == b.y and a.z == b.z
end

function onUse(player, item, fromPosition, target, toPosition, isHotkey)
	local aid = item:getActionId()
	local iid = item:getId()

	if Lote5.BOSS_LEVERS[aid] then
		return Lote5.useBossLever(player, aid)
	end

	-- Merudri Shrines (Three-Fold Path)
	if aid == 60001 then
		local pos = item:getPosition()
		for idx, shrine in ipairs(Lote5.MONK_SHRINES) do
			if samePos(pos, shrine.pos) then
				local count = math.max(0, player:getStorageValue(Storage.WayOfTheMonk.ShrinesCount))
				if count + 1 ~= idx then
					player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("Honour the shrines in order! Next shrine #%d (you have honoured %d/10).", count + 1, count))
					return true
				end
				if player:getLevel() < shrine.level then
					player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("You need level %d to commune with Shrine #%d.", shrine.level, idx))
					return true
				end
				player:setStorageValue(Storage.WayOfTheMonk.Questline, 1)
				player:setStorageValue(Storage.WayOfTheMonk.ShrinesCount, idx)
				if idx >= 10 then player:setStorageValue(Storage.WayOfTheMonk.Completed, 1) end
				player:addExperience(shrine.exp, true)
				if shrine.itemId and shrine.itemId > 0 and player:isMonk() then
					player:addItem(shrine.itemId, 1, true)
				end
				pos:sendMagicEffect(CONST_ME_AVATAR_APPEAR or CONST_ME_MAGIC_GREEN)
				if iid == Lote5.SHRINE_DORMANT_ID then
					item:transform(Lote5.SHRINE_ACTIVE_ID)
					addEvent(function()
						local t = Tile(pos)
						if t then
							local it = t:getItemById(Lote5.SHRINE_ACTIVE_ID)
							if it then it:transform(Lote5.SHRINE_DORMANT_ID) end
						end
					end, 15000)
				end
				player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("You honoured Merudri Shrine %d/10 and gained enlightenment (+%d XP).", idx, shrine.exp))
				return true
			end
		end
		return true
	end

	-- Doomforge Altar (upgrade Inferniarch base + 5 Doomforged Embers -> Rending/Draining/Siphoning)
	if aid == 60002 then
		local cands = {}
		for _, rec in ipairs(Lote5.DOOMFORGE_RECIPES) do
			if player:getItemCount(rec.base) > 0 then table.insert(cands, rec) end
		end
		if #cands == 0 then
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Carry a base Inferniarch weapon and 5 Doomforged Embers to forge Rending, Draining, or Siphoning variants here.")
			return true
		end
		if player:getItemCount(Lote5.EMBER_ID) < 5 then
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You need 5 Doomforged Embers to temper an Inferniarch weapon.")
			return true
		end
		local chosen = cands[math.random(#cands)]
		player:removeItem(chosen.base, 1)
		player:removeItem(Lote5.EMBER_ID, 5)
		player:addItem(chosen.result, 1, true)
		player:getPosition():sendMagicEffect(CONST_ME_FIREAREA)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "The Doomforge tempered your weapon into a " .. chosen.name .. "!")
		return true
	end

	-- Graveborn Crypt Shrine (offer 1 of each 5 Crypt Runes -> random Crypt Breaker/Slicer/Splitter/Jaw/Bile relic)
	if aid == 60003 then
		for _, rid in ipairs(Lote5.CRYPT_RUNES) do
			if player:getItemCount(rid) < 1 then
				player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Offer one of each of the 5 Crypt Runes (Fiery, Icy, Deathly, Ancient, Necromantic) dropped in Roost of the Graveborn.")
				return true
			end
		end
		for _, rid in ipairs(Lote5.CRYPT_RUNES) do player:removeItem(rid, 1) end
		local rw = Lote5.GRAVEBORN_POOL[math.random(#Lote5.GRAVEBORN_POOL)]
		player:addItem(rw.id, 1, true)
		player:getPosition():sendMagicEffect(CONST_ME_MORTAREA)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "The Graveborn Guardian Spirit cleansed the runes and bestowed a " .. rw.name .. "!")
		return true
	end

	-- Stellar Moonsilver Altar (Moonsilver weapon + 3 Moonsilver Ingots -> Stellar Moonsilver)
	if aid == 60004 then
		for _, rec in ipairs(Lote5.STELLAR_RECIPES) do
			if player:getItemCount(rec.base) > 0 then
				if player:getItemCount(Lote5.MOON_INGOT_ID) < 3 then
					player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You need 3 Moonsilver Ingots to ascend your weapon to Stellar Moonsilver.")
					return true
				end
				player:removeItem(rec.base, 1)
				player:removeItem(Lote5.MOON_INGOT_ID, 3)
				player:addItem(rec.result, 1, true)
				player:getPosition():sendMagicEffect(CONST_ME_HOLYDAMAGE)
				player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Starlight infused your blade into a " .. rec.name .. "!")
				return true
			end
		end
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Bring any Moonsilver weapon and 3 Moonsilver Ingots (dropped by Phosphorus) to ascend it to Stellar Moonsilver.")
		return true
	end

	-- Mystery Coffers
	local pool = Lote5.COFFER_POOLS[iid]
	if pool and #pool > 0 then
		local rw = pool[math.random(#pool)]
		item:remove(1)
		player:addItem(rw.id, 1, true)
		player:getPosition():sendMagicEffect(CONST_ME_GIFT_WRAPS)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You opened the coffer and claimed a " .. rw.name .. "!")
		return true
	end

	return false
end
