-- Grand Master Oberon 5-Player Boss Lever (20h cooldown, 20m fight limit)
local function runOberonLever(player, item, fromPosition, bypassConfirm)
	if item.actionid ~= FalconBastion.AID.OBERON_LEVER then
		return false
	end

	-- Check Oberon boss room occupancy (radius 10x8 strictly excludes Anteroom at y=31344)
	local roomSpecs = Game.getSpectators(FalconBastion.POS.OBERON_ROOM_CENTER, false, true, 10, 10, 8, 8)
	if #roomSpecs > 0 then
		player:sendCancelMessage("Someone is already challenging Grand Master Oberon.")
		return true
	end

	-- Collect 1..5 players standing on the waiting tiles (33362..33366, 31344, 9)
	local queue = {}
	local now = os.time()
	for i = 1, #FalconBastion.WAITING_POSITIONS do
		local tile = Tile(FalconBastion.WAITING_POSITIONS[i])
		local topCreature = tile and tile:getTopCreature()
		if topCreature and topCreature:isPlayer() then
			local pGod = StaffRoles and StaffRoles.isGodBypass and StaffRoles.isGodBypass(topCreature)
			if not pGod and topCreature:getLevel() < 250 then
				player:sendCancelMessage("All challengers must be at least level 250.")
				return true
			end
			local timer = topCreature:getStorageValue(Storage.TheOrderOfTheFalcon.OberonTimer)
			if not pGod and timer > now then
				player:sendCancelMessage(topCreature:getName() .. " can face Grand Master Oberon again in " .. FalconBastion.formatDuration(timer - now) .. ".")
				return true
			end
			table.insert(queue, {player = topCreature, pos = FalconBastion.WAITING_POSITIONS[i]})
		end
	end

	if #queue == 0 then
		player:sendCancelMessage("Step onto the waiting tiles before pulling the lever.")
		return true
	end
	if not bypassConfirm and LeverConfirm and #queue < #FalconBastion.WAITING_POSITIONS then
		local leverPos = fromPosition
		return LeverConfirm.requestOrProceed(player, {
			questName = "Grand Master Oberon",
			bossOrGoal = "Grand Master Oberon",
			currentCount = #queue,
			recommendedCount = #FalconBastion.WAITING_POSITIONS,
			refPos = leverPos,
			maxDist = 8,
			onExecute = function(confirmedPlayer)
				local t = Tile(leverPos)
				local curItem = t and (t:getItemById(1945) or t:getItemById(1946))
				if not curItem then return true end
				return runOberonLever(confirmedPlayer, curItem, leverPos, true)
			end
		})
	end

	FalconBastion.clearOberonRoom(false)

	local oberon = Game.createMonster("Grand Master Oberon", FalconBastion.POS.OBERON_ANCHOR, true, true)
	if not oberon then
		player:sendCancelMessage("Grand Master Oberon could not be summoned right now.")
		return true
	end
	oberon:setReward(true)
	FalconBastion.initOberon(oberon)

	for i = 1, #queue do
		local challenger = queue[i].player
		challenger:setStorageValue(Storage.TheOrderOfTheFalcon.OberonTimer, now + 20 * 3600)
		queue[i].pos:sendMagicEffect(CONST_ME_POFF)
		challenger:teleportTo(FalconBastion.POS.OBERON_ARENA_ENTER)
		challenger:setDirection(DIRECTION_NORTH)
		FalconBastion.POS.OBERON_ARENA_ENTER:sendMagicEffect(CONST_ME_TELEPORT)
		challenger:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You have 20 minutes to defeat Grand Master Oberon.")
	end

	item:transform(item.itemid == 1945 and 1946 or 1945)

	FalconBastion.oberonTimeoutEvent = addEvent(function()
		FalconBastion.clearOberonRoom(true)
	end, 20 * 60 * 1000)

	return true
end

function onUse(player, item, fromPosition, target, toPosition, isHotkey)
	return runOberonLever(player, item, fromPosition, false)
end
