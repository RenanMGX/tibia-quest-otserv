-- Shared boss-lever room manager (Heart of Destruction, Ferumbras' Ascendant, etc.)
-- Pure ASCII to keep ISO-8859-1 compatibility on OTX 3.7.

BossLevers = BossLevers or {}
BossLevers.sessions = BossLevers.sessions or {}

local function formatRemaining(seconds)
	if seconds <= 0 then
		return "0m"
	end
	local days = math.floor(seconds / 86400)
	local hours = math.floor((seconds % 86400) / 3600)
	local mins = math.floor((seconds % 3600) / 60)
	local parts = {}
	if days > 0 then
		parts[#parts + 1] = days .. "d"
	end
	if hours > 0 or days > 0 then
		parts[#parts + 1] = hours .. "h"
	end
	parts[#parts + 1] = mins .. "m"
	return table.concat(parts, " ")
end

local function resetLeverItem(pos)
	local tile = Tile(pos)
	if not tile then
		return
	end
	local lever = tile:getItemById(9826)
	if lever then
		lever:transform(9825)
	end
end

local function spawnBossDelayed(cfg)
	local specs = Game.getSpectators(cfg.roomCenter, false, false, cfg.rangeX, cfg.rangeX, cfg.rangeY, cfg.rangeY)
	local targetName = cfg.bossName:lower()
	local altName = cfg.bossAltName and cfg.bossAltName:lower() or nil
	for i = 1, #specs do
		local spec = specs[i]
		if spec:isMonster() then
			local nm = spec:getName():lower()
			if nm == targetName or (altName and nm == altName) then
				return
			end
		end
	end

	local monster = Game.createMonster(cfg.bossName, cfg.bossPos, false, true)
	if monster and cfg.rewardBoss then
		monster:setReward(true)
	end
end

local function timeoutRoom(cfg, sessionId)
	if BossLevers.sessions[cfg.key] ~= sessionId then
		return
	end
	local exitPos = cfg.exitPos or cfg.waitPositions[1]
	local specs = Game.getSpectators(cfg.roomCenter, false, false, cfg.rangeX, cfg.rangeX, cfg.rangeY, cfg.rangeY)
	for i = 1, #specs do
		local spec = specs[i]
		if spec:isPlayer() then
			spec:teleportTo(exitPos)
			exitPos:sendMagicEffect(CONST_ME_TELEPORT)
			spec:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Time expired inside the " .. (cfg.displayName or cfg.bossName) .. " arena.")
		elseif spec:isMonster() then
			spec:remove()
		end
	end
end

function BossLevers.handleUse(player, item, fromPosition, cfg, bypassConfirm)
	if not player then
		return true
	end
	if item.itemid ~= 9825 and item.itemid ~= 9826 then
		return false
	end

	local storePlayers = {}
	for i = 1, #cfg.waitPositions do
		local tile = Tile(cfg.waitPositions[i])
		if tile then
			local creature = tile:getTopCreature()
			if creature and creature:isPlayer() then
				storePlayers[#storePlayers + 1] = creature
			end
		end
	end

	local minPlayers = cfg.minPlayers or 1
	if #storePlayers < minPlayers then
		player:sendCancelMessage("Stand on the entry tiles to challenge " .. (cfg.displayName or cfg.bossName) .. ".")
		return true
	end

	local minLevel = cfg.minLevel or 1
	local now = os.time()
	for i = 1, #storePlayers do
		local p = storePlayers[i]
		local pGod = StaffRoles and StaffRoles.isGodBypass and StaffRoles.isGodBypass(p)
		if not pGod and p:getLevel() < minLevel then
			player:sendCancelMessage(p:getName() .. " must be at least level " .. minLevel .. " to enter.")
			return true
		end
		if not pGod and cfg.cooldownStorage and cfg.cooldownSeconds and cfg.cooldownSeconds > 0 then
			local cdUntil = p:getStorageValue(cfg.cooldownStorage)
			if cdUntil > now then
				local msg = p:getName() .. " must wait " .. formatRemaining(cdUntil - now) .. " before challenging " .. (cfg.displayName or cfg.bossName) .. " again."
				player:sendCancelMessage(msg)
				if p ~= player then
					p:sendCancelMessage(msg)
				end
				return true
			end
		end
	end

	local playersInside = Game.getSpectators(cfg.roomCenter, false, true, cfg.rangeX, cfg.rangeX, cfg.rangeY, cfg.rangeY)
	if #playersInside > 0 then
		player:sendCancelMessage("There is already a team inside the " .. (cfg.displayName or cfg.bossName) .. " room.")
		return true
	end

	local recCount = cfg.recommendedPlayers or #cfg.waitPositions
	if not bypassConfirm and LeverConfirm and #storePlayers < recCount then
		local leverPos = fromPosition
		local expectedItemId = item.itemid
		return LeverConfirm.requestOrProceed(player, {
			questName = cfg.displayName or cfg.bossName,
			bossOrGoal = cfg.bossName,
			currentCount = #storePlayers,
			recommendedCount = recCount,
			refPos = leverPos,
			maxDist = 10,
			onExecute = function(confirmedPlayer)
				local t = Tile(leverPos)
				local curItem = t and (t:getItemById(9825) or t:getItemById(9826) or t:getItemById(expectedItemId))
				if not curItem then return true end
				return BossLevers.handleUse(confirmedPlayer, curItem, leverPos, cfg, true)
			end
		})
	end

	local leftover = Game.getSpectators(cfg.roomCenter, false, false, cfg.rangeX, cfg.rangeX, cfg.rangeY, cfg.rangeY)
	for i = 1, #leftover do
		if not leftover[i]:isPlayer() then
			leftover[i]:remove()
		end
	end

	local sessionId = (BossLevers.sessions[cfg.key] or 0) + 1
	BossLevers.sessions[cfg.key] = sessionId

	for i = 1, #storePlayers do
		local p = storePlayers[i]
		local pGod = StaffRoles and StaffRoles.isGodBypass and StaffRoles.isGodBypass(p)
		if not pGod and cfg.cooldownStorage and cfg.cooldownSeconds and cfg.cooldownSeconds > 0 then
			p:setStorageValue(cfg.cooldownStorage, now + cfg.cooldownSeconds)
		end
		p:getPosition():sendMagicEffect(CONST_ME_POFF)
		local dest = cfg.enterPositions[math.min(i, #cfg.enterPositions)]
		p:teleportTo(dest)
		dest:sendMagicEffect(CONST_ME_ENERGYAREA)
		if cfg.direction then
			p:setDirection(cfg.direction)
		end
	end

	if item.itemid == 9825 then
		item:transform(9826)
		addEvent(resetLeverItem, 2000, fromPosition)
	end

	addEvent(spawnBossDelayed, cfg.spawnDelayMs or 3000, cfg)
	if cfg.timeoutSeconds and cfg.timeoutSeconds > 0 then
		addEvent(timeoutRoom, cfg.timeoutSeconds * 1000, cfg, sessionId)
	end
	return true
end
