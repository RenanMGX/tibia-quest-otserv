-- Edron Falcon Outpost Ritual & Investigation
function onUse(player, item, fromPosition, target, toPosition, isHotkey)
	local aid = item.actionid

	-- 1. Chest with Page From a Mystic Book (AID 63100)
	if aid == FalconBastion.AID.EDRON_PAGE_CHEST then
		if player:getStorageValue(Storage.TheOrderOfTheFalcon.Questline) < 1 then
			player:setStorageValue(Storage.TheOrderOfTheFalcon.Questline, 1)
		end
		if player:getStorageValue(Storage.TheOrderOfTheFalcon.PageTaken) >= 1 and player:getItemCount(FalconBastion.ITEMS.PAGE_MYSTIC_BOOK) > 0 then
			if player:getItemCount(FalconBastion.ITEMS.BUCKET) < 1 and player:getItemCount(FalconBastion.ITEMS.BUCKET_CHALK) < 1 then
				player:addItem(FalconBastion.ITEMS.BUCKET, 1)
				player:sendTextMessage(MESSAGE_INFO_DESCR, "You take an empty bucket from the chest for the chalk ritual.")
				return true
			end
			player:sendTextMessage(MESSAGE_INFO_DESCR, "The chest is empty.")
			return true
		end
		local page = player:addItem(FalconBastion.ITEMS.PAGE_MYSTIC_BOOK, 1)
		if page then
			page:setAttribute(ITEM_ATTRIBUTE_TEXT, "CERTAGIA SALABANTHR DANNHE GENT'HO\n\nPerform the chalk ritual upon the stone symbol beneath a night sky.")
			player:setStorageValue(Storage.TheOrderOfTheFalcon.PageTaken, 1)
			if player:getItemCount(FalconBastion.ITEMS.BUCKET) < 1 and player:getItemCount(FalconBastion.ITEMS.BUCKET_CHALK) < 1 then
				player:addItem(FalconBastion.ITEMS.BUCKET, 1) -- auto bucket
			end
			player:sendTextMessage(MESSAGE_INFO_DESCR, "You have found a page from a mystic book.")
		else
			player:sendCancelMessage("You do not have enough space to carry this.")
		end
		return true
	end

	-- 2. Direct click on Chalk Floor (AID 63101)
	if aid == FalconBastion.AID.EDRON_CHALK then
		local emptyBucket = player:getItemById(FalconBastion.ITEMS.BUCKET, true, 0)
		if not emptyBucket then
			player:sendCancelMessage("You need an empty bucket to scoop this chalk.")
			return true
		end
		return FalconBastion.handleChalkBucket(player, emptyBucket, item:getPosition())
	end

	-- 3. Ritual Circle (use Bucket Filled with Chalk 33256 on circle OR click circle directly)
	local usingChalkBucket = (item.itemid == FalconBastion.ITEMS.BUCKET_CHALK)
	local targetCircle = (aid == FalconBastion.AID.EDRON_RITUAL) or (usingChalkBucket and target and target.actionid == FalconBastion.AID.EDRON_RITUAL)
	if targetCircle then
		local godBypass = StaffRoles and StaffRoles.isGodBypass and StaffRoles.isGodBypass(player)
		if not godBypass and player:getLevel() < 250 then
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You must be at least level 250 to endure the power of the Falcon Bastion.")
			return true
		end
		if not godBypass and not FalconBastion.hasNewFrontier(player) then
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You must complete The New Frontier Quest before crossing into Zao's outer reaches.")
			return true
		end

		local hasAccess = godBypass or player:getStorageValue(Storage.TheOrderOfTheFalcon.BastionAccess) >= 1
		if not hasAccess or usingChalkBucket then
			if not godBypass and player:getItemCount(FalconBastion.ITEMS.PAGE_MYSTIC_BOOK) < 1 then
				player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You need the page from the mystic book to recite the ritual words.")
				return true
			end
			if usingChalkBucket then
				if not godBypass then
					item:transform(FalconBastion.ITEMS.BUCKET)
				end
			elseif not godBypass then
				if not player:removeItem(FalconBastion.ITEMS.BUCKET_CHALK, 1) then
					player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You must draw the ritual with a bucket filled with chalk.")
					return true
				end
				player:addItem(FalconBastion.ITEMS.BUCKET, 1)
			end
			if player:getStorageValue(Storage.TheOrderOfTheFalcon.Questline) < 1 then
				player:setStorageValue(Storage.TheOrderOfTheFalcon.Questline, 1)
			end
			player:setStorageValue(Storage.TheOrderOfTheFalcon.BastionAccess, 1)
			player:say("CERTAGIA SALABANTHR DANNHE GENT'HO", TALKTYPE_MONSTER_SAY)
		end

		fromPosition:sendMagicEffect(CONST_ME_PURPLEENERGY)
		player:teleportTo(FalconBastion.POS.BASTION_ENTRANCE)
		FalconBastion.POS.BASTION_ENTRANCE:sendMagicEffect(CONST_ME_TELEPORT)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You are transported to the Falcon Bastion.")
		return true
	end

	return false
end
