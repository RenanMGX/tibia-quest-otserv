-- Lote 2: Soul War Actions

function onUse(player, item, fromPosition, target, toPosition, isHotkey)
	local aid = item:getActionId()
	local iid = item:getId()
	local godBypass = StaffRoles and StaffRoles.isGodBypass and StaffRoles.isGodBypass(player)

	-- 1. Boss Levers (59721..59726)
	if SoulWar.BOSS_LEVERS[aid] then
		return SoulWar.useBossLever(player, item, aid)
	end

	-- 2. Final Reward Chest (59704)
	if aid == 59704 then
		if not godBypass and player:getStorageValue(Storage.SoulWar.MegalomaniaKilled) < 1 then
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You need to defeat Goshnar's Megalomania to claim this reward.")
			return true
		end
		if not godBypass and player:getStorageValue(Storage.SoulWar.FinalReward) >= 1 then
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You have already claimed your Soul War reward.")
			return true
		end
		local rw = SoulWar.FINAL_REWARDS[math.random(#SoulWar.FINAL_REWARDS)]
		player:addItem(rw.id, 1, true)
		player:setStorageValue(Storage.SoulWar.FinalReward, 1)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You have found a " .. rw.name .. "!")
		player:getPosition():sendMagicEffect(CONST_ME_GIFT_WRAPS)
		return true
	end

	-- 3. Hatred Boss Access Portal/Vortex (59708)
	if aid == 59708 then
		local mask = math.max(0, player:getStorageValue(Storage.SoulWar.RottenShrinesMask))
		if not godBypass and mask < 15 then
			local done = 0
			for b = 0, 3 do
				if bit.band(mask, bit.lshift(1, b)) ~= 0 then
					done = done + 1
				end
			end
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("You still need to activate all 4 Rotten Wasteland shrines (%d/4).", done))
			return true
		end
		local dest = Position(33774, 31604, 14)
		player:getPosition():sendMagicEffect(CONST_ME_TELEPORT)
		player:teleportTo(dest)
		dest:sendMagicEffect(CONST_ME_TELEPORT)
		return true
	end

	-- 4. Rotten Wasteland 4 Shrines (59709 / shrine itemids)
	local sbit = SoulWar.ID.SHRINES[iid]
	if aid == 59709 or sbit then
		local mask = math.max(0, player:getStorageValue(Storage.SoulWar.RottenShrinesMask))
		local useBit = sbit or 1
		if bit.band(mask, useBit) ~= 0 then
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You have already activated this shrine.")
			return true
		end
		mask = bit.bor(mask, useBit)
		player:setStorageValue(Storage.SoulWar.RottenShrinesMask, mask)
		local done = 0
		for b = 0, 3 do
			if bit.band(mask, bit.lshift(1, b)) ~= 0 then
				done = done + 1
			end
		end
		player:getPosition():sendMagicEffect(CONST_ME_HOLYAREA)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("You activated a Rotten Wasteland shrine (%d/4).", done))
		return true
	end

	-- 5. Bag You Desire (37049)
	if iid == SoulWar.ID.BAG_YOU_DESIRE then
		local rw = SoulWar.FINAL_REWARDS[math.random(#SoulWar.FINAL_REWARDS)]
		item:remove(1)
		player:addItem(rw.id, 1, true)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You opened the Bag You Desire and found a " .. rw.name .. "!")
		player:getPosition():sendMagicEffect(CONST_ME_GIFT_WRAPS)
		return true
	end

	-- 6. Mirror in Mirrored Nightmare (36881)
	if iid == SoulWar.ID.MIRROR then
		Game.createMonster("Mirror Image", player:getPosition(), true, true)
		item:transform(SoulWar.ID.BROKEN_MIRROR)
		addEvent(function(p)
			local tile = Tile(p)
			if tile then
				local brk = tile:getItemById(SoulWar.ID.BROKEN_MIRROR)
				if brk then
					brk:transform(SoulWar.ID.MIRROR)
				end
			end
		end, 30000, fromPosition)
		return true
	end

	-- 7. Ebb and Flow Door (36878)
	if iid == SoulWar.ID.EBB_DOOR then
		local ppos = player:getPosition()
		local dest = Position(toPosition.x, toPosition.y, toPosition.z)
		if ppos.y < toPosition.y then
			dest.y = toPosition.y + 1
		else
			dest.y = toPosition.y - 1
		end
		player:teleportTo(dest)
		dest:sendMagicEffect(CONST_ME_TELEPORT)
		return true
	end

	-- 8. Sorrow on Ashes/Spark/Flame/Blaze of Burning Hatred (36887)
	if iid == SoulWar.ID.SORROW then
		if target and target:isCreature() and target:isMonster() and target:getName():find("Burning Hatred") then
			item:remove(1)
			local cur = math.max(0, Game.getStorageValue(GlobalStorage.SoulWar.BurningHatredTime))
			Game.setStorageValue(GlobalStorage.SoulWar.BurningHatredTime, cur + 15)
			player:say("The flame of hatred is doused!", TALKTYPE_MONSTER_SAY)
			target:getPosition():sendMagicEffect(CONST_ME_POFF)
			return true
		end
		return false
	end

	-- 9. Some Mortal Essence (36960) or Cleansed Sanity (36995) on Greedy Maw (36959)
	if iid == SoulWar.ID.MORTAL_ESSENCE or iid == SoulWar.ID.CLEANSED_SANITY then
		if target and target:isItem() and target:getId() == SoulWar.ID.GREEDY_MAW then
			local cdKey = (iid == SoulWar.ID.MORTAL_ESSENCE) and Storage.SoulWar.GreedyMawCooldown or Storage.SoulWar.CleansedSanityCooldown
			local cd = player:getStorageValue(cdKey)
			if cd > os.time() then
				player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("Wait %d seconds before doing that again.", cd - os.time()))
				return true
			end
			player:setStorageValue(cdKey, os.time() + 15)
			item:remove(1)
			target:getPosition():sendMagicEffect(CONST_ME_DRAWBLOOD)
			local drain = math.max(0, Game.getStorageValue(GlobalStorage.SoulWar.CrueltyDefenseDrain))
			Game.setStorageValue(GlobalStorage.SoulWar.CrueltyDefenseDrain, drain + 10)
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "The Greedy Maw weakens Goshnar's defenses!")
			return true
		end
		return false
	end

	-- 10. Spectral Saddle (37027) -> Phantasmal Jade Mount (138)
	if iid == SoulWar.ID.SPECTRAL_SADDLE then
		if player:hasMount(SoulWar.PHANTASMAL_JADE_MOUNT) then
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You already own the Phantasmal Jade mount.")
			return true
		end
		if player:getItemCount(SoulWar.ID.SKULL_OF_A_BEAST) >= 1 and (player:getItemCount(SoulWar.ID.SPECTRAL_HORSESHOE) >= 4 or player:getItemCount(SoulWar.ID.SPECTRAL_HORSESHOES) >= 1) then
			player:removeItem(SoulWar.ID.SKULL_OF_A_BEAST, 1)
			if player:getItemCount(SoulWar.ID.SPECTRAL_HORSESHOES) >= 1 then
				player:removeItem(SoulWar.ID.SPECTRAL_HORSESHOES, 1)
			else
				player:removeItem(SoulWar.ID.SPECTRAL_HORSESHOE, 4)
			end
			item:remove(1)
			player:addMount(SoulWar.PHANTASMAL_JADE_MOUNT)
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You have tamed the Phantasmal Jade mount!")
			player:getPosition():sendMagicEffect(CONST_ME_HOLYAREA)
		else
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You need 1 Spectral Saddle, 1 The Skull of a Beast, and 4 Spectral Horseshoes to assemble Phantasmal Jade.")
		end
		return true
	end

	return false
end
