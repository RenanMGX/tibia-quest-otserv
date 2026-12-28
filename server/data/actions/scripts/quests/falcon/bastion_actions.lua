-- Falcon Bastion Boats, Brass-Shod Chests, Forge Anvil, Soeren Doors, Debate Books & Frozen Dragon
local brassShodRewards = {
	{id = 32518, count = 1, name = "a patch of fine cloth", weight = 25},
	{id = 2152, count = 8, name = "8 platinum coins", weight = 25},
	{id = 9971, count = 1, name = "a gold ingot", weight = 20},
	{id = 2168, count = 1, name = "a life ring", weight = 15},
	{id = 9994, count = 1, name = "roasted dragon wings", weight = 15}
}

local function rollBrassShodReward()
	local total = 0
	for i = 1, #brassShodRewards do
		total = total + brassShodRewards[i].weight
	end
	local roll = math.random(1, total)
	local acc = 0
	for i = 1, #brassShodRewards do
		acc = acc + brassShodRewards[i].weight
		if roll <= acc then
			return brassShodRewards[i]
		end
	end
	return brassShodRewards[1]
end

local function getChestIndex(pos)
	for i = 1, #FalconBastion.CHEST_POSITIONS do
		local c = FalconBastion.CHEST_POSITIONS[i]
		if c.x == pos.x and c.y == pos.y and c.z == pos.z then
			return c.idx
		end
	end
	return ((pos.x + pos.y + pos.z) % 7) + 1
end

local function forgeEscutcheon(player, anvilPos)
	if player:getItemCount(FalconBastion.ITEMS.FALCON_SHIELD) < 1
		or player:getItemCount(FalconBastion.ITEMS.GRANT_OF_ARMS) < 1
		or player:getItemCount(FalconBastion.ITEMS.PATCH_FINE_CLOTH) < 1 then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "To forge a Falcon Escutcheon you need a Falcon Shield, a Grant of Arms, and a Patch of Fine Cloth.")
		return true
	end
	if not player:removeItem(FalconBastion.ITEMS.FALCON_SHIELD, 1) then
		return true
	end
	if not player:removeItem(FalconBastion.ITEMS.GRANT_OF_ARMS, 1) then
		player:addItem(FalconBastion.ITEMS.FALCON_SHIELD, 1)
		return true
	end
	if not player:removeItem(FalconBastion.ITEMS.PATCH_FINE_CLOTH, 1) then
		player:addItem(FalconBastion.ITEMS.FALCON_SHIELD, 1)
		player:addItem(FalconBastion.ITEMS.GRANT_OF_ARMS, 1)
		return true
	end

	player:addItem(FalconBastion.ITEMS.FALCON_ESCUTCHEON, 1)
	anvilPos:sendMagicEffect(CONST_ME_FIREAREA)
	anvilPos:sendMagicEffect(CONST_ME_BLOCKHIT)
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You forge the Falcon Shield, Grant of Arms, and Patch of Fine Cloth into a Falcon Escutcheon!")
	return true
end

local function toggleSoerenDoor(item, position)
	local id = item.itemid
	if id == 12692 then
		item:transform(12695)
		return true
	elseif id == 12695 then
		local tile = Tile(position)
		if tile then
			tile:relocateTo(Position(position.x, position.y + 1, position.z))
		end
		item:transform(12692)
		return true
	elseif id == 12701 then
		item:transform(12703)
		return true
	elseif id == 12703 then
		local tile = Tile(position)
		if tile then
			tile:relocateTo(Position(position.x + 1, position.y, position.z))
		end
		item:transform(12701)
		return true
	end
	return false
end

function FalconBastion.useBoat(player, aid)
	local godBypass = StaffRoles and StaffRoles.isGodBypass and StaffRoles.isGodBypass(player)
	if aid == FalconBastion.AID.ZAO_BOAT_TO_BASTION then
		if not godBypass and player:getStorageValue(Storage.TheOrderOfTheFalcon.BoatShortcut) < 1
			and player:getStorageValue(Storage.TheOrderOfTheFalcon.DominusKilled) < 1 then
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You must first reach the Falcon Bastion through Edron and defeat Grand Canon Dominus to use this boat.")
			return true
		end
		if not godBypass and (player:getLevel() < 250 or not FalconBastion.hasNewFrontier(player)) then
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You need level 250 and The New Frontier Quest completed to board.")
			return true
		end
		player:setStorageValue(Storage.TheOrderOfTheFalcon.BoatShortcut, 1)
		player:teleportTo(FalconBastion.POS.BASTION_SW_DOCK_ARRIVAL)
		FalconBastion.POS.BASTION_SW_DOCK_ARRIVAL:sendMagicEffect(CONST_ME_WATERSPLASH)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You sail across to the Falcon Bastion docks.")
		return true
	end

	if aid == FalconBastion.AID.BASTION_BOAT_TO_ZAO then
		if not godBypass and player:getStorageValue(Storage.TheOrderOfTheFalcon.BoatShortcut) < 1
			and player:getStorageValue(Storage.TheOrderOfTheFalcon.DominusKilled) < 1 then
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "The Falcon garrison still watches the docks. Defeat Grand Canon Dominus to unlock this boat shortcut.")
			return true
		end
		player:setStorageValue(Storage.TheOrderOfTheFalcon.BoatShortcut, 1)
		player:teleportTo(FalconBastion.POS.ZAO_DOCK_ARRIVAL)
		FalconBastion.POS.ZAO_DOCK_ARRIVAL:sendMagicEffect(CONST_ME_WATERSPLASH)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You sail across to the Zao Steppe shore.")
		return true
	end

	if aid == FalconBastion.AID.BASTION_NORTH_BOAT then
		player:teleportTo(FalconBastion.POS.DOMINUS_ISLAND_ARRIVAL)
		FalconBastion.POS.DOMINUS_ISLAND_ARRIVAL:sendMagicEffect(CONST_ME_WATERSPLASH)
		return true
	end

	if aid == FalconBastion.AID.DOMINUS_BOAT then
		player:teleportTo(FalconBastion.POS.BASTION_NORTH_DOCK_ARRIVAL)
		FalconBastion.POS.BASTION_NORTH_DOCK_ARRIVAL:sendMagicEffect(CONST_ME_WATERSPLASH)
		return true
	end

	return false
end

function onUse(player, item, fromPosition, target, toPosition, isHotkey)
	if toggleSoerenDoor(item, fromPosition) then
		return true
	end

	local aid = item.actionid

	-- 1. Return Portal click fallback
	if aid == FalconBastion.AID.BASTION_RETURN_PORTAL then
		player:teleportTo(FalconBastion.POS.EDRON_OUTPOST_ENTER)
		FalconBastion.POS.EDRON_OUTPOST_ENTER:sendMagicEffect(CONST_ME_TELEPORT)
		return true
	end

	-- 2. Bastion Boats
	if FalconBastion.useBoat(player, aid) then
		return true
	end

	-- 3. Brass-Shod Chests (20h personal cooldown per chest)
	if aid == FalconBastion.AID.BRASS_SHOD_CHEST then
		local idx = getChestIndex(item:getPosition())
		local storage = Storage.TheOrderOfTheFalcon.ChestBase + idx
		local now = os.time()
		local nextAt = player:getStorageValue(storage)
		if nextAt > now then
			player:sendTextMessage(MESSAGE_INFO_DESCR, "The chest is empty. Come back in " .. FalconBastion.formatDuration(nextAt - now) .. ".")
			return true
		end
		local reward = rollBrassShodReward()
		local added = player:addItem(reward.id, reward.count)
		if not added then
			player:sendCancelMessage("You do not have enough space to take the contents.")
			return true
		end
		player:setStorageValue(storage, now + 20 * 3600)
		item:getPosition():sendMagicEffect(CONST_ME_MAGIC_GREEN)
		player:sendTextMessage(MESSAGE_INFO_DESCR, "You have found " .. reward.name .. ".")
		return true
	end

	-- 4. Falcon Escutcheon Forge Anvil
	if aid == FalconBastion.AID.FORGE_ANVIL then
		return forgeEscutcheon(player, item:getPosition())
	end
	if (item.itemid == FalconBastion.ITEMS.PATCH_FINE_CLOTH or item.itemid == FalconBastion.ITEMS.GRANT_OF_ARMS)
		and target and target.actionid == FalconBastion.AID.FORGE_ANVIL then
		return forgeEscutcheon(player, target:getPosition())
	end

	-- 5. Verbal Debate Books I..IX (AID 63111..63119)
	if aid >= FalconBastion.AID.BOOK_START and aid <= FalconBastion.AID.BOOK_END then
		local bookIdx = aid - FalconBastion.AID.BOOK_START + 1
		local book = FalconBastion.BOOKS[bookIdx]
		if book then
			player:setStorageValue(Storage.TheOrderOfTheFalcon.BookBitBase + bookIdx, 1)
			local totalRead = FalconBastion.countReadBooks(player)
			player:setStorageValue(Storage.TheOrderOfTheFalcon.BookMask, totalRead)
			player:showTextDialog(item.itemid, book.text)
			player:sendTextMessage(MESSAGE_STATUS_DEFAULT, string.format("You studied %s (%d/9 volumes read).", book.title, totalRead))
		end
		return true
	end

	-- 6. Cracked Wall / Cracks inside Bastion (AID 63120)
	if aid == FalconBastion.AID.CRACKED_WALL then
		if player:getStorageValue(Storage.TheOrderOfTheFalcon.CrownedTreeWarmth) < 1 then
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Faint warmth seeps through the cracks. Perhaps the ancient tree below the bastion knows their secret.")
			return true
		end
		fromPosition:sendMagicEffect(CONST_ME_POFF)
		if fromPosition.z == 5 then
			player:teleportTo(FalconBastion.POS.THAWING_DRAGON_CHAMBER)
			FalconBastion.POS.THAWING_DRAGON_CHAMBER:sendMagicEffect(CONST_ME_ICEAREA)
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You slip through the cracked wall into the frozen chamber.")
		else
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "A cold draft whistles through the cracks in the stone.")
		end
		return true
	end

	-- 7. Frozen Dragon on the Wall -> awakens Thawing Dragon Lord (AID 63164)
	if aid == FalconBastion.AID.FROZEN_DRAGON then
		if player:getStorageValue(Storage.TheOrderOfTheFalcon.CrownedTreeWarmth) < 1 then
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "The frozen dragon remains inert. Seek the Crowned Tree beneath the courtyard and ask it for warmth.")
			return true
		end
		local now = os.time()
		if FalconBastion.thawingCooldown > now then
			player:sendCancelMessage("The dragon's ice shell has recently been shattered.")
			return true
		end
		FalconBastion.thawingCooldown = now + 600
		local boss = Game.createMonster("Thawing Dragon Lord", FalconBastion.POS.THAWING_DRAGON_SPAWN, true, false)
		if boss then
			FalconBastion.POS.THAWING_DRAGON_SPAWN:sendMagicEffect(CONST_ME_GIANTICE)
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "The frozen dragon thaws and awakens!")
		end
		return true
	end

	return false
end
