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
				if idx == 5 then
					player:addOutfitAddon(1247, 1)
					player:addOutfitAddon(1248, 1)
				elseif idx >= 10 then
					player:addOutfitAddon(1247, 1)
					player:addOutfitAddon(1248, 1)
					player:addOutfitAddon(1247, 2)
					player:addOutfitAddon(1248, 2)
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
		local godBypass = StaffRoles and StaffRoles.isGodBypass and StaffRoles.isGodBypass(player)
		local cands = {}
		for _, rec in ipairs(Lote5.DOOMFORGE_RECIPES) do
			if player:getItemCount(rec.base) > 0 then table.insert(cands, rec) end
		end
		if #cands == 0 then
			if godBypass then
				cands = Lote5.DOOMFORGE_RECIPES
			else
				player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Carry a base Inferniarch weapon and 5 Doomforged Embers to forge Rending, Draining, or Siphoning variants here.")
				return true
			end
		end
		if not godBypass and player:getItemCount(Lote5.EMBER_ID) < 5 then
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You need 5 Doomforged Embers to temper an Inferniarch weapon.")
			return true
		end
		local chosen = cands[math.random(#cands)]
		if not godBypass then
			player:removeItem(chosen.base, 1)
			player:removeItem(Lote5.EMBER_ID, 5)
		end
		player:addItem(chosen.result, 1, true)
		player:getPosition():sendMagicEffect(CONST_ME_FIREAREA)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "The Doomforge tempered your weapon into a " .. chosen.name .. "!")
		return true
	end

	-- Graveborn Crypt Shrine (offer 1 of each 5 Crypt Runes -> random Crypt Breaker/Slicer/Splitter/Jaw/Bile relic)
	if aid == 60003 then
		local godBypass = StaffRoles and StaffRoles.isGodBypass and StaffRoles.isGodBypass(player)
		if not godBypass then
			for _, rid in ipairs(Lote5.CRYPT_RUNES) do
				if player:getItemCount(rid) < 1 then
					player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Offer one of each of the 5 Crypt Runes (Fiery, Icy, Deathly, Ancient, Necromantic) dropped in Roost of the Graveborn.")
					return true
				end
			end
			for _, rid in ipairs(Lote5.CRYPT_RUNES) do player:removeItem(rid, 1) end
		end
		local rw = Lote5.GRAVEBORN_POOL[math.random(#Lote5.GRAVEBORN_POOL)]
		player:addItem(rw.id, 1, true)
		player:getPosition():sendMagicEffect(CONST_ME_MORTAREA)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "The Graveborn Guardian Spirit cleansed the runes and bestowed a " .. rw.name .. "!")
		return true
	end

	-- Stellar Moonsilver Altar (Moonsilver weapon + 3 Moonsilver Ingots or 1 Auric Moon Sigil -> Stellar Moonsilver)
	if aid == 60004 then
		for _, rec in ipairs(Lote5.STELLAR_RECIPES) do
			if player:getItemCount(rec.base) > 0 then
				if player:getItemCount(40427) >= 1 then
					player:removeItem(rec.base, 1)
					player:removeItem(40427, 1)
				elseif player:getItemCount(Lote5.MOON_INGOT_ID) >= 3 then
					player:removeItem(rec.base, 1)
					player:removeItem(Lote5.MOON_INGOT_ID, 3)
				else
					player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You need 3 Moonsilver Ingots or 1 Auric Moon Sigil to ascend your weapon to Stellar Moonsilver.")
					return true
				end
				player:addItem(rec.result, 1, true)
				player:getPosition():sendMagicEffect(CONST_ME_HOLYDAMAGE)
				player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Starlight infused your weapon into a " .. rec.name .. "!")
				return true
			end
		end
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Bring any Moonsilver weapon and 3 Moonsilver Ingots or 1 Auric Moon Sigil (from Phosphorus) to ascend it to Stellar Moonsilver.")
		return true
	end

	-- Illuminated Warrior Shrine (Z=1 Radiant Sanctum: Scraps of a Radiant Attire -> Outfit 1320/1321 + Addons 1 & 2)
	if aid == 60050 then
		local godBypass = StaffRoles and StaffRoles.isGodBypass and StaffRoles.isGodBypass(player)
		local scraps = player:getItemCount(40429)
		if not (player:hasOutfit(1320, 0) or player:hasOutfit(1321, 0)) then
			if not godBypass and scraps < 2500 then
				player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("Bring 2500 Scraps of a Radiant Attire to unlock the Illuminated Warrior outfit (you have %d).", scraps))
				return true
			end
			if not godBypass then
				player:removeItem(40429, 2500)
			end
			player:addOutfit(1320)
			player:addOutfit(1321)
			player:setStorageValue(Storage.MakeBelieve.IlluminatedOutfit, 1)
			player:getPosition():sendMagicEffect(CONST_ME_HOLYDAMAGE)
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You unlocked the Illuminated Warrior outfit!")
			return true
		elseif not (player:hasOutfit(1320, 1) and player:hasOutfit(1321, 1)) then
			if not godBypass and scraps < 1250 then
				player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("Bring 1250 Scraps of a Radiant Attire to unlock Illuminated Warrior Addon 1 (you have %d).", scraps))
				return true
			end
			if not godBypass then
				player:removeItem(40429, 1250)
			end
			player:addOutfitAddon(1320, 1)
			player:addOutfitAddon(1321, 1)
			player:setStorageValue(Storage.MakeBelieve.IlluminatedAddon1, 1)
			player:getPosition():sendMagicEffect(CONST_ME_HOLYDAMAGE)
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You unlocked Illuminated Warrior Addon 1!")
			return true
		elseif not (player:hasOutfit(1320, 2) and player:hasOutfit(1321, 2)) then
			if not godBypass and scraps < 1250 then
				player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("Bring 1250 Scraps of a Radiant Attire to unlock Illuminated Warrior Addon 2 (you have %d).", scraps))
				return true
			end
			if not godBypass then
				player:removeItem(40429, 1250)
			end
			player:addOutfitAddon(1320, 2)
			player:addOutfitAddon(1321, 2)
			player:setStorageValue(Storage.MakeBelieve.IlluminatedAddon2, 1)
			player:getPosition():sendMagicEffect(CONST_ME_HOLYDAMAGE)
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You mastered the full Illuminated Warrior outfit!")
			return true
		else
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You have already unlocked the full Illuminated Warrior outfit and both addons.")
			return true
		end
	end

	-- Cloud in a Bottle (40430) -> Tames Mount 140 Radiant Nimbus
	if iid == 40430 then
		if player:hasMount(140) then
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You already own the Radiant Nimbus mount.")
			return true
		end
		item:remove(1)
		local pos = player:getPosition()
		local inSky = (pos.x >= 33925 and pos.x <= 34065 and pos.y >= 32535 and pos.y <= 32734 and pos.z >= 1 and pos.z <= 6)
		if inSky or math.random(100) <= 65 then
			player:addMount(140)
			pos:sendMagicEffect(CONST_ME_HOLYDAMAGE)
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "A sunlit cloud unfurls from the bottle and bonds with you! (Mounted: Radiant Nimbus)")
		else
			pos:sendMagicEffect(CONST_ME_POFF)
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "The sunlit cloud dissipated... Use it inside Radiant Skyhold/Ascendancy for guaranteed taming!")
		end
		return true
	end

	-- Gilded Bell (40431) -> Rings inside Radiant Skyhold / Ascendancy to summon Devoted ambush
	if iid == 40431 then
		local pos = player:getPosition()
		local inRadiant = (pos.x >= 33925 and pos.x <= 34065 and pos.y >= 32535 and pos.y <= 32734 and pos.z >= 1 and pos.z <= 6)
		if not inRadiant then
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "The Gilded Bell only echoes within Radiant Skyhold or Radiant Ascendancy.")
			return true
		end
		local now = os.time()
		local cd = player:getStorageValue(Storage.MakeBelieve.BellCooldown)
		if cd > now then
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("Wait %d seconds before ringing another Gilded Bell.", cd - now))
			return true
		end
		local waves = {
			[6] = { "Devoted Radiant Acolyte", "Devoted Radiant Warden", "Radiant Acolyte", "Radiant Warden" },
			[5] = { "Devoted Radiant Templar", "Devoted Radiant Paragon", "Radiant Templar", "Radiant Paragon" },
		}
		local pack = waves[pos.z] or { "Devoted Radiant Zealot", "Devoted Radiant Inquisitor", "Devoted Radiant Warden", "Radiant Zealot" }
		item:remove(1)
		player:setStorageValue(Storage.MakeBelieve.BellCooldown, now + 30)
		pos:sendMagicEffect(CONST_ME_SOUND_YELLOW)
		local spawned = 0
		for _, mname in ipairs(pack) do
			local sp = Position(pos.x + math.random(-2, 2), pos.y + math.random(-2, 2), pos.z)
			local m = Game.createMonster(mname, sp, false, true) or Game.createMonster(mname, pos, true, true)
			if m then spawned = spawned + 1 end
		end
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("The Gilded Bell rings aloud! %d Devoted Radiant guardians answer the call!", spawned))
		return true
	end

	-- Lunar Ascension Orb (40433) -> Rare blessing
	if iid == 40433 then
		if player:getLevel() < 300 then
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You need level 300 to absorb a Lunar Ascension Orb.")
			return true
		end
		local now = os.time()
		local cd = player:getStorageValue(Storage.MakeBelieve.OrbUsed)
		if cd > now then
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("You can absorb another Lunar Ascension Orb in %d minutes.", math.ceil((cd - now) / 60)))
			return true
		end
		item:remove(1)
		player:setStorageValue(Storage.MakeBelieve.OrbUsed, now + 3600)
		local gainXp = (player:getLevel() >= 800) and 2500000 or 1200000
		player:addExperience(gainXp, true)
		player:addHealth(player:getMaxHealth())
		player:addMana(player:getMaxMana())
		player:getPosition():sendMagicEffect(CONST_ME_HOLYDAMAGE)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("Lunar starlight surges through your veins (+%d XP and full restoration)!", gainXp))
		return true
	end

	-- Scraps of a Radiant Attire (40429) progress hint
	if iid == 40429 then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("You carry %d Scraps of a Radiant Attire. Take them to the Illuminated Warrior Shrine in Radiant Sanctum (Z=1): 2500 for base, 1250 per addon.", player:getItemCount(40429)))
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
