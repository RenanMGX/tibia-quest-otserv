local mirrorCycle = {
	[36111] = 36112,
	[36112] = 36113,
	[36113] = 36114,
	[36114] = 36111,
}

local function isCask(id)
	for i = 1, #CobraBastion.CASKS do
		if CobraBastion.CASKS[i] == id then return true end
	end
	return false
end

function onUse(player, item, fromPosition, target, toPosition, isHotkey)
	local aid = item:getActionId()
	local iid = item:getId()

	-- Ankrahmun shore <-> Cobra Bastion raft
	if aid == 30255 then
		local dest = Position(33384, 32627, 7)
		player:getPosition():sendMagicEffect(CONST_ME_TELEPORT)
		player:teleportTo(dest)
		dest:sendMagicEffect(CONST_ME_TELEPORT)
		if player:getStorageValue(Storage.TheOrderOfTheCobra.Questline) < 1 then
			player:setStorageValue(Storage.TheOrderOfTheCobra.Questline, 1)
		end
		return true
	elseif aid == 30256 then
		local dest = Position(33314, 32647, 6)
		player:getPosition():sendMagicEffect(CONST_ME_TELEPORT)
		player:teleportTo(dest)
		dest:sendMagicEffect(CONST_ME_TELEPORT)
		return true
	end

	-- Custodian tunnel door (aid 46851 or 36569)
	if aid == 46851 then
		local pos = player:getPosition()
		if pos.y <= 32798 then
			player:teleportTo(Position(33376, 32799, 8))
		else
			player:teleportTo(Position(33376, 32797, 8))
		end
		player:getPosition():sendMagicEffect(CONST_ME_TELEPORT)
		return true
	elseif aid == 36569 then
		if player:getStorageValue(Storage.TheOrderOfTheCobra.GaffirKilled) < 1 then
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "The power of Gaffir won't let you pass this door!")
			return true
		end
		local pos = player:getPosition()
		if pos.x <= 33366 then
			player:teleportTo(Position(33367, pos.y, pos.z))
		else
			player:teleportTo(Position(33365, pos.y, pos.z))
		end
		return true
	end

	-- Cobra Flask (fill empty / pour poisoned flask on casks)
	if iid == CobraBastion.FLASK_EMPTY_ID then
		if target and target:isItem() and (target:getId() == 4188 or target:getId() == 4189 or target:getId() == 4190 or isCask(target:getId())) then
			item:transform(CobraBastion.FLASK_FULL_ID)
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You fill the cobra flask.")
		end
		return true
	elseif iid == CobraBastion.FLASK_FULL_ID then
		if target and target:isItem() and isCask(target:getId()) then
			target:getPosition():sendMagicEffect(CONST_ME_GREEN_RINGS)
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You pour the deadly toxin into the cobra bastion's supplies! Stand back!")
			item:transform(CobraBastion.FLASK_EMPTY_ID)
			Game.setStorageValue(GlobalStorage.TheOrderOfTheCobra.CobraFlask, os.time() + 30 * 60)
		end
		return true
	end

	-- Scarlett Etzel Boss Lever (aid 40004)
	local function runScarlettLever(pExec, leverPos, bypassConfirm)
		if not bypassConfirm and pExec:getPosition() ~= Position(33395, 32661, 6) then
			pExec:sendCancelMessage("Stand at the front tile to pull the lever.")
			return true
		end
		local specs = Game.getSpectators(CobraBastion.ROOM_CENTER, false, true, 12, 12, 12, 12)
		if #specs > 0 then
			pExec:sendCancelMessage("There is already someone fighting Scarlett Etzel.")
			leverPos:sendMagicEffect(CONST_ME_POFF)
			return true
		end
		local players = {}
		for _, entry in ipairs(CobraBastion.PLAYER_POSITIONS) do
			local tile = Tile(entry.pos)
			local cr = tile and tile:getTopCreature()
			if cr and cr:isPlayer() then
				players[#players + 1] = cr
			end
		end
		if #players == 0 then
			pExec:sendCancelMessage("Stand at the front tile to pull the lever.")
			return true
		end
		local now = os.time()
		for _, p in ipairs(players) do
			local pGod = StaffRoles and StaffRoles.isGodBypass and StaffRoles.isGodBypass(p)
			if not pGod and (p:getStorageValue(Storage.TheOrderOfTheCobra.GaffirKilled) < 1
				or p:getStorageValue(Storage.TheOrderOfTheCobra.CustodianKilled) < 1
				or p:getStorageValue(Storage.TheOrderOfTheCobra.QuaidKilled) < 1) then
				pExec:sendTextMessage(MESSAGE_EVENT_ADVANCE, p:getName() .. " must defeat Gaffir, Custodian, and Guard Captain Quaid first.")
				leverPos:sendMagicEffect(CONST_ME_POFF)
				return true
			end
			local cd = p:getStorageValue(Storage.TheOrderOfTheCobra.ScarlettTimer)
			if not pGod and cd > now then
				pExec:sendCancelMessage(p:getName() .. " must wait before challenging Scarlett Etzel again.")
				leverPos:sendMagicEffect(CONST_ME_POFF)
				return true
			end
		end
		if not bypassConfirm and LeverConfirm and #players < #CobraBastion.PLAYER_POSITIONS then
			return LeverConfirm.requestOrProceed(pExec, {
				questName = "Scarlett Etzel",
				bossOrGoal = "Scarlett Etzel",
				currentCount = #players,
				recommendedCount = #CobraBastion.PLAYER_POSITIONS,
				refPos = leverPos,
				maxDist = 8,
				onExecute = function(cp)
					return runScarlettLever(cp, leverPos, true)
				end
			})
		end
		if not CobraBastion.startScarlett(players) then
			pExec:sendCancelMessage("Unable to start the Scarlett Etzel encounter right now.")
		end
		return true
	end
	if aid == 40004 then
		return runScarlettLever(player, fromPosition, false)
	end

	-- Cobra Bastion passage doors (36495-36496 horizontal, 36497-36498 vertical)
	if iid == 36495 or iid == 36496 then
		local doorPos = item:getPosition()
		local ppos = player:getPosition()
		if ppos.y == doorPos.y then
			return false
		end
		local dest = Position(doorPos.x, ppos.y < doorPos.y and doorPos.y + 1 or doorPos.y - 1, doorPos.z)
		local tile = Tile(dest)
		if tile and tile:queryAdd(player, bit.bor(FLAG_IGNOREBLOCKCREATURE, FLAG_PATHFINDING)) == RETURNVALUE_NOERROR then
			player:teleportTo(dest)
			dest:sendMagicEffect(CONST_ME_POFF)
		end
		return true
	elseif iid == 36497 or iid == 36498 then
		local doorPos = item:getPosition()
		local ppos = player:getPosition()
		if ppos.x == doorPos.x then
			return false
		end
		local dest = Position(ppos.x < doorPos.x and doorPos.x + 1 or doorPos.x - 1, doorPos.y, doorPos.z)
		local tile = Tile(dest)
		if tile and tile:queryAdd(player, bit.bor(FLAG_IGNOREBLOCKCREATURE, FLAG_PATHFINDING)) == RETURNVALUE_NOERROR then
			player:teleportTo(dest)
			dest:sendMagicEffect(CONST_ME_POFF)
		end
		return true
	end

	-- Scarlett room: mirrors, Galthen's chestplate, metal wall (aid 40003)
	if aid == 40003 then
		local godBypass = StaffRoles and StaffRoles.isGodBypass and StaffRoles.isGodBypass(player)
		if not godBypass and (player:getStorageValue(Storage.TheOrderOfTheCobra.GaffirKilled) < 1
			or player:getStorageValue(Storage.TheOrderOfTheCobra.CustodianKilled) < 1
			or player:getStorageValue(Storage.TheOrderOfTheCobra.QuaidKilled) < 1) then
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You are not allowed to use this yet.")
			return true
		end
		if mirrorCycle[iid] then
			item:transform(mirrorCycle[iid])
			item:getPosition():sendMagicEffect(CONST_ME_POFF)
		elseif iid == CobraBastion.ARMOR_ID then
			return CobraBastion.useArmor(player, item)
		elseif iid == CobraBastion.METAL_WALL_ID then
			if player:getPosition().y <= 32666 then
				player:teleportTo(Position(33395, 32668, 6))
			else
				player:teleportTo(Position(33395, 32666, 6))
			end
		end
		return true
	end

	return false
end
