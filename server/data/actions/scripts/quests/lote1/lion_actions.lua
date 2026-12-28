function onUse(player, item, fromPosition, target, toPosition, isHotkey)
	local aid = item:getActionId()
	local godBypass = StaffRoles and StaffRoles.isGodBypass and StaffRoles.isGodBypass(player)

	-- Edron <-> Bounac Rowboat (aid 59602 / 59603)
	if aid == 59602 then
		if not godBypass and player:getLevel() < 250 then
			player:sendCancelMessage("You need at least level 250.")
			toPosition:sendMagicEffect(CONST_ME_POFF)
			return true
		end
		local dest = Position(32423, 32448, 7)
		toPosition:sendMagicEffect(CONST_ME_WATERSPLASH)
		player:teleportTo(dest)
		dest:sendMagicEffect(CONST_ME_WATERSPLASH)
		if player:getStorageValue(Storage.TheOrderOfTheLion.Questline) < 1 then
			player:setStorageValue(Storage.TheOrderOfTheLion.Questline, 1)
		end
		return true
	elseif aid == 59603 then
		local dest = Position(33183, 31756, 7)
		toPosition:sendMagicEffect(CONST_ME_WATERSPLASH)
		player:teleportTo(dest)
		dest:sendMagicEffect(CONST_ME_WATERSPLASH)
		return true
	end

	-- Bounac Elevator (aid 59604)
	if aid == 59604 then
		if player:getPosition() ~= Position(32371, 32496, 7) then
			Position(32371, 32496, 7):sendMagicEffect(CONST_ME_POFF)
		else
			local dest = Position(32374, 32497, 3)
			player:teleportTo(dest)
			dest:sendMagicEffect(CONST_ME_POFF)
		end
		return true
	end

	-- Bounac / Citadel quest doors (aid 47402 / 47403 / 47601)
	if aid == 47402 or aid == 47403 or aid == 47601 then
		local ppos = player:getPosition()
		local ipos = item:getPosition()
		local dx = ipos.x - ppos.x
		local dy = ipos.y - ppos.y
		if math.abs(dx) + math.abs(dy) == 1 then
			player:teleportTo(Position(ipos.x + dx, ipos.y + dy, ipos.z))
			player:getPosition():sendMagicEffect(CONST_ME_POFF)
		end
		return true
	end

	-- Drume Skirmish Lever (aid 59601)
	local function runDrumeLever(pExec, leverPos, bypassConfirm)
		if not bypassConfirm and pExec:getPosition() ~= LionBastion.FIRST_PLAYER_POS then
			pExec:sendCancelMessage("Stand on the starting tile next to the lever.")
			return true
		end
		local specs = Game.getSpectators(LionBastion.CENTER_POS, false, true, LionBastion.RANGE_X, LionBastion.RANGE_X, LionBastion.RANGE_Y, LionBastion.RANGE_Y)
		if #specs ~= 0 then
			pExec:sendCancelMessage("There's someone already in the skirmish.")
			pExec:getPosition():sendMagicEffect(CONST_ME_POFF)
			return true
		end
		local players = {}
		for x = LionBastion.FIRST_PLAYER_POS.x, LionBastion.FIRST_PLAYER_POS.x + 4 do
			local tile = Tile(Position(x, LionBastion.FIRST_PLAYER_POS.y, LionBastion.FIRST_PLAYER_POS.z))
			local cr = tile and tile:getTopCreature()
			if cr and cr:isPlayer() then
				players[#players + 1] = cr
			end
		end
		if #players == 0 then
			pExec:sendCancelMessage("Stand on the starting tile next to the lever.")
			return true
		end
		local now = os.time()
		for _, p in ipairs(players) do
			local pGod = StaffRoles and StaffRoles.isGodBypass and StaffRoles.isGodBypass(p)
			if not pGod and p:getStorageValue(Storage.TheOrderOfTheLion.DrumeTimer) > now then
				pExec:sendCancelMessage(p:getName() .. " has already fought in the skirmish in the last 10 hours.")
				pExec:getPosition():sendMagicEffect(CONST_ME_POFF)
				return true
			end
		end
		if not bypassConfirm and LeverConfirm and #players < 5 then
			return LeverConfirm.requestOrProceed(pExec, {
				questName = "Drume Skirmish (Lion Bastion)",
				bossOrGoal = "Drume & Lion Usurpers",
				currentCount = #players,
				recommendedCount = 5,
				refPos = leverPos,
				maxDist = 8,
				onExecute = function(cp)
					return runDrumeLever(cp, leverPos, true)
				end
			})
		end
		if not LionBastion.startDrume(players) then
			pExec:sendCancelMessage("There was an error starting the skirmish.")
		end
		return true
	end
	if aid == 59601 then
		return runDrumeLever(player, fromPosition, false)
	end

	return false
end
