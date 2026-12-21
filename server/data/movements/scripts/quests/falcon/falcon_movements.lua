-- Falcon Bastion Movements (Boats, Underground Sparks, Oberon Lobby Flames, Return Portal)
function onStepIn(creature, item, position, fromPosition)
	local player = creature:getPlayer()
	if not player then
		return true
	end

	local aid = item.actionid

	-- 1. Return Portal inside Falcon Bastion Courtyard -> Edron Outpost
	if aid == FalconBastion.AID.BASTION_RETURN_PORTAL then
		player:teleportTo(FalconBastion.POS.EDRON_OUTPOST_ENTER)
		FalconBastion.POS.EDRON_OUTPOST_ENTER:sendMagicEffect(CONST_ME_TELEPORT)
		return true
	end

	-- 2. Bastion Boats (StepIn support for small boat type="teleport")
	if aid == FalconBastion.AID.ZAO_BOAT_TO_BASTION
		or aid == FalconBastion.AID.BASTION_BOAT_TO_ZAO
		or aid == FalconBastion.AID.BASTION_NORTH_BOAT
		or aid == FalconBastion.AID.DOMINUS_BOAT then
		return FalconBastion.useBoat(player, aid)
	end

	-- 3. Underground Sparks z=8 (33310,31325,8) -> z=9 (33329,31332,9), requires Dazed Leaf Golem slain
	if aid == FalconBastion.AID.FIRE_BARRIER then
		if player:getStorageValue(Storage.TheOrderOfTheFalcon.DazedLeafGolemKilled) < 1 then
			player:teleportTo(fromPosition, true)
			fromPosition:sendMagicEffect(CONST_ME_ENERGYAREA)
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You cannot pass this barrier yet. Defeat the Dazed Leaf Golem first.")
			return true
		end
		player:teleportTo(FalconBastion.POS.OBERON_CAVE_Z9)
		FalconBastion.POS.OBERON_CAVE_Z9:sendMagicEffect(CONST_ME_TELEPORT)
		return true
	end

	-- 4. Underground Exit Sparks z=9 (33329,31333,9) -> z=8 (33308,31325,8)
	if aid == FalconBastion.AID.SPARKS_EXIT then
		player:teleportTo(FalconBastion.POS.UNDERGROUND_EXIT_Z8)
		FalconBastion.POS.UNDERGROUND_EXIT_Z8:sendMagicEffect(CONST_ME_TELEPORT)
		return true
	end

	-- 5. Lobby Mystic Flames z=9 (33296..33298,31287..31289,9) -> Oberon Anteroom (33363,31342,9)
	if aid == FalconBastion.AID.OBERON_LOBBY_TP then
		local now = os.time()
		local timer = player:getStorageValue(Storage.TheOrderOfTheFalcon.OberonTimer)
		if timer > now then
			player:teleportTo(fromPosition, true)
			fromPosition:sendMagicEffect(CONST_ME_TELEPORT)
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You have faced Grand Master Oberon in the last 20 hours (" .. FalconBastion.formatDuration(timer - now) .. " remaining).")
			return true
		end
		position:sendMagicEffect(CONST_ME_TELEPORT)
		player:teleportTo(FalconBastion.POS.OBERON_ANTEROOM_ENTER)
		FalconBastion.POS.OBERON_ANTEROOM_ENTER:sendMagicEffect(CONST_ME_TELEPORT)
		return true
	end

	return true
end
