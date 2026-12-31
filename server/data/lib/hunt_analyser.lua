-- HuntAnalyser Server Library
-- Tracks kills, XP gained, corpse loot (valued by NPC sell prices),
-- and supply consumption (valued by NPC buy prices) per player session.
-- Communicates with OTClientV8 module game_huntanalyser via ExtendedOpcode 53.

HuntAnalyser = HuntAnalyser or {}

HuntAnalyser.config = {
	opcode = 53,
	scanDelayMs = 25, -- Runs before AutoLoot (100ms) so all dropped items are still in the corpse
	chunkSize = 3500,
	expPushIntervalSec = 1,
	flushIntervalMs = 250,
	coins = {
		[2148] = 1,     -- gold coin
		[2152] = 100,   -- platinum coin
		[2160] = 10000  -- crystal coin
	}
}

HuntAnalyser.sessions = HuntAnalyser.sessions or {}
HuntAnalyser.clientUsers = HuntAnalyser.clientUsers or {}
HuntAnalyser.chunkSeq = HuntAnalyser.chunkSeq or 0

local function jsonEscape(str)
	str = tostring(str or "")
	str = str:gsub("\\", "\\\\")
	str = str:gsub('"', '\\"')
	str = str:gsub("\n", "\\n")
	str = str:gsub("\r", "\\r")
	str = str:gsub("\t", "\\t")
	return str
end

local function jsonEncode(val)
	local t = type(val)
	if t == "nil" then
		return "null"
	elseif t == "boolean" then
		return val and "true" or "false"
	elseif t == "number" then
		if val ~= val or val == math.huge or val == -math.huge then
			return "0"
		end
		return tostring(math.floor(val) == val and math.floor(val) or val)
	elseif t == "string" then
		return '"' .. jsonEscape(val) .. '"'
	elseif t == "table" then
		local isArray = true
		local maxIndex = 0
		for k, _ in pairs(val) do
			if type(k) ~= "number" or k < 1 or math.floor(k) ~= k then
				isArray = false
				break
			end
			if k > maxIndex then
				maxIndex = k
			end
		end
		local parts = {}
		if isArray and maxIndex > 0 then
			for i = 1, maxIndex do
				parts[#parts + 1] = jsonEncode(val[i])
			end
			return "[" .. table.concat(parts, ",") .. "]"
		else
			for k, v in pairs(val) do
				parts[#parts + 1] = '"' .. jsonEscape(tostring(k)) .. '":' .. jsonEncode(v)
			end
			return "{" .. table.concat(parts, ",") .. "}"
		end
	end
	return "null"
end

local function jsonDecodeSimple(str)
	if type(str) ~= "string" or str == "" then
		return nil
	end
	if json and type(json.decode) == "function" then
		local ok, res = pcall(json.decode, str)
		if ok and type(res) == "table" then
			return res
		end
	end
	local tbl = {}
	for k, v in str:gmatch('"([^"]+)"%s*:%s*"([^"]*)"') do
		tbl[k] = v
	end
	for k, v in str:gmatch('"([^"]+)"%s*:%s*(-?%d+%.?%d*)') do
		tbl[k] = tonumber(v)
	end
	for k, v in str:gmatch('"([^"]+)"%s*:%s*(true|false)') do
		tbl[k] = (v == "true")
	end
	return tbl
end

local function sendChunkedOpcode(player, payload)
	if not player or not player.sendExtendedOpcode then
		return false
	end
	local chunkSize = HuntAnalyser.config.chunkSize
	if #payload <= chunkSize then
		return player:sendExtendedOpcode(HuntAnalyser.config.opcode, payload)
	end
	HuntAnalyser.chunkSeq = (HuntAnalyser.chunkSeq % 1000000) + 1
	local seq = HuntAnalyser.chunkSeq
	local total = math.ceil(#payload / chunkSize)
	for idx = 1, total do
		local s = (idx - 1) * chunkSize + 1
		local e = math.min(idx * chunkSize, #payload)
		local frame = string.format("C|%d|%d|%d|%s", seq, idx, total, payload:sub(s, e))
		if not player:sendExtendedOpcode(HuntAnalyser.config.opcode, frame) then
			return false
		end
	end
	return true
end

function HuntAnalyser.getSellPrice(itemId)
	local coinVal = HuntAnalyser.config.coins[itemId]
	if coinVal then
		return coinVal
	end
	if HuntAnalyserPrices and HuntAnalyserPrices.sell then
		return HuntAnalyserPrices.sell[itemId] or 0
	end
	return 0
end

function HuntAnalyser.getBuyPrice(itemId)
	if HuntAnalyserPrices and HuntAnalyserPrices.buy then
		return HuntAnalyserPrices.buy[itemId] or 0
	end
	return 0
end

local function clearPendingDeltas(session)
	session.gen = (session.gen or 1) + 1
	session.dirty = false
	session.flushScheduled = false
	session.pendingMonsters = {}
	session.pendingLootIds = {}
	session.pendingSupplyIds = {}
end

local function newSession()
	return {
		running = false,
		baseElapsed = 0,
		startedAt = 0,
		kills = 0,
		monsters = {},
		xpGained = 0,
		lootValue = 0,
		lootItems = {},
		supplyCost = 0,
		supplyItems = {},
		lastPushSec = 0,
		gen = 1,
		dirty = false,
		flushScheduled = false,
		pendingMonsters = {},
		pendingLootIds = {},
		pendingSupplyIds = {}
	}
end

function HuntAnalyser.getSession(playerOrId)
	local pid = type(playerOrId) == "number" and playerOrId or (playerOrId and playerOrId:getId())
	if not pid then
		return nil
	end
	if not HuntAnalyser.sessions[pid] then
		HuntAnalyser.sessions[pid] = newSession()
	end
	return HuntAnalyser.sessions[pid]
end

function HuntAnalyser.getElapsedSeconds(session)
	if not session then
		return 0
	end
	local elapsed = session.baseElapsed or 0
	if session.running and session.startedAt and session.startedAt > 0 then
		elapsed = elapsed + math.max(0, os.time() - session.startedAt)
	end
	return elapsed
end

function HuntAnalyser.start(player)
	local session = HuntAnalyser.getSession(player)
	if not session then
		return
	end
	if not session.running then
		session.running = true
		session.startedAt = os.time()
	end
	HuntAnalyser.sendFullState(player)
end

function HuntAnalyser.pause(player)
	local session = HuntAnalyser.getSession(player)
	if not session then
		return
	end
	if session.running then
		session.baseElapsed = HuntAnalyser.getElapsedSeconds(session)
		session.startedAt = 0
		session.running = false
	end
	HuntAnalyser.sendFullState(player)
end

function HuntAnalyser.reset(player)
	local pid = player and player:getId()
	if not pid then
		return
	end
	local wasRunning = HuntAnalyser.sessions[pid] and HuntAnalyser.sessions[pid].running or false
	local session = newSession()
	if wasRunning then
		session.running = true
		session.startedAt = os.time()
	end
	HuntAnalyser.sessions[pid] = session
	HuntAnalyser.sendFullState(player)
end

function HuntAnalyser.buildFullState(player)
	local session = HuntAnalyser.getSession(player)
	local lootList = {}
	for _, entry in pairs(session.lootItems) do
		lootList[#lootList + 1] = entry
	end
	table.sort(lootList, function(a, b)
		if a.totalValue ~= b.totalValue then
			return a.totalValue > b.totalValue
		end
		return (a.name or "") < (b.name or "")
	end)

	local monsterList = {}
	for name, count in pairs(session.monsters) do
		monsterList[#monsterList + 1] = { name = name, count = count }
	end
	table.sort(monsterList, function(a, b)
		if a.count ~= b.count then
			return a.count > b.count
		end
		return a.name < b.name
	end)

	local supplyList = {}
	for _, entry in pairs(session.supplyItems) do
		supplyList[#supplyList + 1] = entry
	end
	table.sort(supplyList, function(a, b)
		if a.totalCost ~= b.totalCost then
			return a.totalCost > b.totalCost
		end
		return (a.name or "") < (b.name or "")
	end)

	return {
		action = "state",
		running = session.running,
		elapsed = HuntAnalyser.getElapsedSeconds(session),
		kills = session.kills,
		xpGained = session.xpGained,
		lootValue = session.lootValue,
		supplyCost = session.supplyCost,
		lootItems = lootList,
		monsters = monsterList,
		supplyItems = supplyList
	}
end

function HuntAnalyser.sendFullState(player)
	if not player or not HuntAnalyser.clientUsers[player:getId()] then
		return false
	end
	local session = HuntAnalyser.sessions[player:getId()]
	if session then
		clearPendingDeltas(session)
		session.lastPushSec = os.time()
	end
	local payload = jsonEncode(HuntAnalyser.buildFullState(player))
	return sendChunkedOpcode(player, payload)
end

local function flushPendingUpdate(playerId, expectedGen)
	local player = Player(playerId)
	if not player or not HuntAnalyser.clientUsers[playerId] then
		return
	end
	local session = HuntAnalyser.sessions[playerId]
	if not session or session.gen ~= expectedGen then
		return
	end
	session.flushScheduled = false
	if not session.dirty then
		return
	end
	session.dirty = false

	local monstersDelta = {}
	if session.pendingMonsters then
		for mName, _ in pairs(session.pendingMonsters) do
			monstersDelta[#monstersDelta + 1] = { name = mName, count = session.monsters[mName] or 0 }
		end
		session.pendingMonsters = {}
	end

	local lootDelta = {}
	if session.pendingLootIds then
		for itemId, _ in pairs(session.pendingLootIds) do
			local e = session.lootItems[itemId]
			if e then
				lootDelta[#lootDelta + 1] = {
					id = e.id,
					clientId = e.clientId,
					name = e.name,
					count = e.count,
					unitPrice = e.unitPrice,
					totalValue = e.totalValue
				}
			end
		end
		session.pendingLootIds = {}
	end

	local supplyDelta = {}
	if session.pendingSupplyIds then
		for itemId, _ in pairs(session.pendingSupplyIds) do
			local e = session.supplyItems[itemId]
			if e then
				supplyDelta[#supplyDelta + 1] = {
					id = e.id,
					clientId = e.clientId,
					name = e.name,
					count = e.count,
					unitCost = e.unitCost,
					totalCost = e.totalCost
				}
			end
		end
		session.pendingSupplyIds = {}
	end

	local extra = {}
	if #monstersDelta > 0 then
		extra.monstersDelta = monstersDelta
		if #monstersDelta == 1 then
			extra.monster = monstersDelta[1]
		end
	end
	if #lootDelta > 0 then
		extra.lootDelta = lootDelta
	end
	if #supplyDelta > 0 then
		extra.supplyDelta = supplyDelta
	end

	local msg = {
		action = "update",
		running = session.running,
		elapsed = HuntAnalyser.getElapsedSeconds(session),
		kills = session.kills,
		xpGained = session.xpGained,
		lootValue = session.lootValue,
		supplyCost = session.supplyCost
	}
	for k, v in pairs(extra) do
		msg[k] = v
	end
	session.lastPushSec = os.time()
	sendChunkedOpcode(player, jsonEncode(msg))
end

local function scheduleSessionFlush(player, session)
	if not player or not session then
		return
	end
	local pid = player:getId()
	if not HuntAnalyser.clientUsers[pid] then
		return
	end
	session.dirty = true
	if not session.flushScheduled then
		session.flushScheduled = true
		addEvent(flushPendingUpdate, HuntAnalyser.config.flushIntervalMs or 250, pid, session.gen or 1)
	end
end

local function collectContainerItems(container, outItems)
	if not container or not container.getSize then
		return
	end
	local size = container:getSize()
	for i = 0, size - 1 do
		local item = container:getItem(i)
		if item then
			if item:isContainer() then
				collectContainerItems(item, outItems)
			else
				local itemId = item:getId()
				local count = item:getCount() or 1
				local itemType = item:getType()
				local clientId = itemType and itemType:getClientId() or itemId
				local name = itemType and itemType:getName() or ("Item " .. tostring(itemId))
				if not outItems[itemId] then
					outItems[itemId] = {
						id = itemId,
						clientId = clientId,
						name = name,
						count = 0
					}
				end
				outItems[itemId].count = outItems[itemId].count + count
			end
		end
	end
end

function HuntAnalyser.scanCorpse(playerId, pos, expectedCorpseId, monsterName)
	local player = Player(playerId)
	if not player then
		return
	end
	local session = HuntAnalyser.getSession(playerId)
	if not session or not session.running then
		return
	end

	local tile = Tile(pos)
	if not tile then
		return
	end

	local tileItems = tile:getItems()
	if not tileItems then
		return
	end

	local corpse = nil
	for i = 1, #tileItems do
		local item = tileItems[i]
		if item and item:isContainer() then
			local corpseOwner = item:getAttribute(ITEM_ATTRIBUTE_CORPSEOWNER)
			local isOwner = (corpseOwner == playerId) or (corpseOwner == 0 and expectedCorpseId and expectedCorpseId > 0 and item:getId() == expectedCorpseId)
			local isCorpseMatch = (expectedCorpseId and expectedCorpseId > 0 and item:getId() == expectedCorpseId) or item:getType():isCorpse()
			if isOwner and isCorpseMatch then
				corpse = item
				break
			end
		end
	end

	if not corpse then
		return
	end

	local dropped = {}
	collectContainerItems(corpse, dropped)

	local anyLoot = false
	for itemId, info in pairs(dropped) do
		anyLoot = true
		local unitPrice = HuntAnalyser.getSellPrice(itemId)
		local addedValue = unitPrice * info.count
		session.lootValue = session.lootValue + addedValue

		local entry = session.lootItems[itemId]
		if not entry then
			entry = {
				id = itemId,
				clientId = info.clientId,
				name = info.name,
				count = 0,
				unitPrice = unitPrice,
				totalValue = 0
			}
			session.lootItems[itemId] = entry
		end
		entry.count = entry.count + info.count
		entry.totalValue = entry.totalValue + addedValue

		session.pendingLootIds = session.pendingLootIds or {}
		session.pendingLootIds[itemId] = true
	end

	if anyLoot then
		if monsterName then
			session.pendingMonsters = session.pendingMonsters or {}
			session.pendingMonsters[monsterName] = true
		end
		scheduleSessionFlush(player, session)
	end
end

function HuntAnalyser.onKill(player, target)
	if not player or not target or not target:isMonster() then
		return
	end
	if target:getMaster() then
		return
	end
	local session = HuntAnalyser.getSession(player)
	if not session or not session.running then
		return
	end

	local monsterName = target:getName() or "Monster"
	session.kills = session.kills + 1
	session.monsters[monsterName] = (session.monsters[monsterName] or 0) + 1

	local monsterType = target:getType()
	local corpseId = monsterType and monsterType:getCorpseId() or 0
	addEvent(HuntAnalyser.scanCorpse, HuntAnalyser.config.scanDelayMs, player:getId(), target:getPosition(), corpseId, monsterName)

	session.pendingMonsters = session.pendingMonsters or {}
	session.pendingMonsters[monsterName] = true
	scheduleSessionFlush(player, session)
end

function HuntAnalyser.recordExp(player, exp)
	if not player or not exp or exp <= 0 then
		return
	end
	local session = HuntAnalyser.getSession(player)
	if not session or not session.running then
		return
	end
	local amount = math.floor(exp)
	if amount <= 0 then
		return
	end
	session.xpGained = session.xpGained + amount

	local now = os.time()
	if now - (session.lastPushSec or 0) >= HuntAnalyser.config.expPushIntervalSec then
		scheduleSessionFlush(player, session)
	end
end

function HuntAnalyser.recordSupply(player, itemId, count)
	if not player or not itemId then
		return
	end
	local session = HuntAnalyser.getSession(player)
	if not session or not session.running then
		return
	end
	count = math.max(1, math.floor(count or 1))
	local unitCost = HuntAnalyser.getBuyPrice(itemId)
	local addedCost = unitCost * count
	session.supplyCost = session.supplyCost + addedCost

	local itemType = ItemType(itemId)
	local clientId = itemType and itemType:getClientId() or itemId
	local name = itemType and itemType:getName() or ("Item " .. tostring(itemId))

	local entry = session.supplyItems[itemId]
	if not entry then
		entry = {
			id = itemId,
			clientId = clientId,
			name = name,
			count = 0,
			unitCost = unitCost,
			totalCost = 0
		}
		session.supplyItems[itemId] = entry
	end
	entry.count = entry.count + count
	entry.totalCost = entry.totalCost + addedCost

	session.pendingSupplyIds = session.pendingSupplyIds or {}
	session.pendingSupplyIds[itemId] = true
	scheduleSessionFlush(player, session)
end

function HuntAnalyser.onLogout(player)
	if not player then
		return
	end
	local pid = player:getId()
	HuntAnalyser.clientUsers[pid] = nil
	HuntAnalyser.sessions[pid] = nil
end

function HuntAnalyser.handleExtendedOpcode(player, opcode, buffer)
	if not player or opcode ~= HuntAnalyser.config.opcode then
		return
	end
	local data = jsonDecodeSimple(buffer)
	if not data or not data.action then
		return
	end

	local pid = player:getId()
	HuntAnalyser.clientUsers[pid] = true

	if data.action == "hello" or data.action == "sync" then
		HuntAnalyser.sendFullState(player)
	elseif data.action == "start" then
		HuntAnalyser.start(player)
	elseif data.action == "pause" then
		HuntAnalyser.pause(player)
	elseif data.action == "reset" then
		HuntAnalyser.reset(player)
	end
end
