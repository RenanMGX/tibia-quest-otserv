SeasonalEvents = SeasonalEvents or {}

SeasonalEvents.events = {
	christmas = {
		key = "christmas",
		name = "Evento de Natal",
		shortName = "Natal",
		command = "!natal",
		startMonth = 12,
		startDay = 20,
		endMonth = 12,
		endDay = 28,
		xpBonusPercent = 25,
		storageDaily = 50301,
		effect = CONST_ME_GIFT_WRAPS,
		secondaryEffect = CONST_ME_FIREWORK_RED,
		startBroadcast = "[EVENTO DE NATAL] Ho Ho Ho! O Evento Sazonal de Natal começou! As cidades estão decoradas, todos ganham +25% XP e presentes diários! Digite !natal para resgatar seu presente de hoje.",
		endBroadcast = "[EVENTO DE NATAL] O Evento Sazonal de Natal foi encerrado. Obrigado por celebrar conosco!",
		loginMessage = "[EVENTO DE NATAL] Feliz Natal! Bônus ativo: +25% XP! Use !natal para ver ou resgatar seu presente diário.",
		rewards = {
			{ id = 6531, count = 1, name = "Santa Hat" },
			{ id = 2688, count = 5, name = "Candy Cane" },
			{ id = 2111, count = 10, name = "Snowball" },
			{ id = 21399, count = 1, name = "Golden Raid Token" },
			{ id = 9074, count = 1, name = "Mystery Box" },
			{ id = 2160, count = 3, name = "Crystal Coin" }
		}
	},
	new_year = {
		key = "new_year",
		name = "Evento de Ano Novo",
		shortName = "Ano Novo",
		command = "!anonovo",
		startMonth = 12,
		startDay = 29,
		endMonth = 1,
		endDay = 4,
		xpBonusPercent = 35,
		storageDaily = 50302,
		effect = CONST_ME_FIREWORK_YELLOW,
		secondaryEffect = CONST_ME_FIREWORK_BLUE,
		startBroadcast = "[EVENTO DE ANO NOVO] Feliz Ano Novo! O Evento Sazonal de Réveillon começou! As cidades estão em festa, todos ganham +35% XP e recompensas diárias! Digite !anonovo para resgatar.",
		endBroadcast = "[EVENTO DE ANO NOVO] O Evento Sazonal de Ano Novo foi encerrado. Desejamos um excelente ano a todos!",
		loginMessage = "[EVENTO DE ANO NOVO] Feliz Ano Novo! Bônus ativo: +35% XP! Use !anonovo para ver ou resgatar sua recompensa diária.",
		rewards = {
			{ id = 6578, count = 1, name = "Party Hat" },
			{ id = 6576, count = 5, name = "Fireworks Rocket" },
			{ id = 6572, count = 1, name = "Party Trumpet" },
			{ id = 21399, count = 2, name = "Golden Raid Token" },
			{ id = 9074, count = 1, name = "Mystery Box" },
			{ id = 2160, count = 5, name = "Crystal Coin" }
		}
	}
}

SeasonalEvents.DECOR_ACTION_ID = 50400 -- marca todo enfeite do evento (bloqueia mover/pegar em Player:onMoveItem)
SeasonalEvents.SNOW_GROUND_ID = 670

SeasonalEvents.modes = SeasonalEvents.modes or {}
SeasonalEvents.updatedAt = SeasonalEvents.updatedAt or {}
SeasonalEvents.lastActiveState = SeasonalEvents.lastActiveState or {}
SeasonalEvents.initialized = SeasonalEvents.initialized or false
SeasonalEvents.lastAmbientAt = SeasonalEvents.lastAmbientAt or 0
SeasonalEvents.world = SeasonalEvents.world or { applied = nil, busy = false, token = 0, npcIds = {}, emitters = {}, tick = 0 }

-- ============================================================
-- Horário local consistente com o website (America/Sao_Paulo)
-- Evita reset diário antecipado às 21:00 (-03:00) se o container estiver em UTC.
-- ============================================================

local BRT_ZONES = {
	["america/sao_paulo"] = -3,
	["america/fortaleza"] = -3,
	["america/recife"] = -3,
	["america/bahia"] = -3,
	["america/belem"] = -3,
	["america/maceio"] = -3,
	["america/araguaina"] = -3,
	["brazil/east"] = -3,
	["brt3"] = -3
}

local function getSystemUtcOffsetSeconds(now)
	local localT = os.date("*t", now)
	local utcT = os.date("!*t", now)
	local localCopy = {
		year = localT.year, month = localT.month, day = localT.day,
		hour = localT.hour, min = localT.min, sec = localT.sec, isdst = false
	}
	local utcCopy = {
		year = utcT.year, month = utcT.month, day = utcT.day,
		hour = utcT.hour, min = utcT.min, sec = utcT.sec, isdst = false
	}
	return os.time(localCopy) - os.time(utcCopy)
end

local function getConfiguredUtcFallbackOffset()
	local tz = os.getenv("TZ") or os.getenv("PHP_TIMEZONE") or ""
	local lowerTz = string.lower(tz)
	if lowerTz == "utc" or lowerTz == "etc/utc" or lowerTz == "gmt" then
		return 0
	end
	if lowerTz == "" then
		return -3 * 3600
	end
	local hours = BRT_ZONES[lowerTz]
	if hours then
		return hours * 3600
	end
	return 0
end

function SeasonalEvents.getNowTable(now)
	now = now or os.time()
	if getSystemUtcOffsetSeconds(now) == 0 then
		local fallbackOffset = getConfiguredUtcFallbackOffset()
		if fallbackOffset ~= 0 then
			return os.date("!*t", now + fallbackOffset)
		end
	end
	return os.date("*t", now)
end

function SeasonalEvents.getTodayCode(now)
	local t = SeasonalEvents.getNowTable(now)
	return t.year * 10000 + t.month * 100 + t.day
end

-- ============================================================
-- Banco de dados / modo (auto, forced_on, forced_off)
-- ============================================================

function SeasonalEvents.ensureSchema()
	db.query([[
		CREATE TABLE IF NOT EXISTS `seasonal_events` (
			`event_key` VARCHAR(32) NOT NULL,
			`mode` VARCHAR(16) NOT NULL DEFAULT 'auto',
			`updated_by` VARCHAR(64) NOT NULL DEFAULT '',
			`updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
			PRIMARY KEY (`event_key`)
		) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
	]])

	for key, _ in pairs(SeasonalEvents.events) do
		db.query(string.format(
			"INSERT IGNORE INTO `seasonal_events` (`event_key`, `mode`, `updated_by`) VALUES (%s, 'auto', 'system');",
			db.escapeString(key)
		))
	end
end

function SeasonalEvents.reload()
	local resultId = db.storeQuery("SELECT `event_key`, `mode`, UNIX_TIMESTAMP(`updated_at`) AS `updated_ts` FROM `seasonal_events`;")
	if resultId ~= false then
		local newModes = {}
		local newUpdated = {}
		repeat
			local key = result.getDataString(resultId, "event_key")
			local mode = result.getDataString(resultId, "mode")
			local updatedTs = result.getDataInt(resultId, "updated_ts")
			newModes[key] = mode
			newUpdated[key] = updatedTs
		until not result.next(resultId)
		result.free(resultId)
		SeasonalEvents.modes = newModes
		SeasonalEvents.updatedAt = newUpdated
	end
end

function SeasonalEvents.isDateInWindow(ev, nowTable)
	local md = nowTable.month * 100 + nowTable.day
	local startMd = ev.startMonth * 100 + ev.startDay
	local endMd = ev.endMonth * 100 + ev.endDay

	if startMd <= endMd then
		return md >= startMd and md <= endMd
	end
	-- Cruza a virada do ano (ex.: 29/12 .. 04/01)
	return md >= startMd or md <= endMd
end

function SeasonalEvents.isEventEligible(key)
	local ev = SeasonalEvents.events[key]
	if not ev then
		return false
	end

	local mode = SeasonalEvents.modes[key] or "auto"
	if mode == "forced_on" then
		return true
	elseif mode == "forced_off" then
		return false
	end

	return SeasonalEvents.isDateInWindow(ev, SeasonalEvents.getNowTable())
end

function SeasonalEvents.getActiveEventKey()
	local activeKeys = {}
	for key, _ in pairs(SeasonalEvents.events) do
		if SeasonalEvents.isEventEligible(key) then
			activeKeys[#activeKeys + 1] = key
		end
	end

	if #activeKeys == 0 then
		return nil
	elseif #activeKeys == 1 then
		return activeKeys[1]
	end

	-- Regra de exclusividade: apenas 1 evento sazonal ativo por vez (forced_on > auto; desempate por updated_at)
	table.sort(activeKeys)
	local bestKey = activeKeys[1]
	local bestPriority = (SeasonalEvents.modes[bestKey] == "forced_on") and 2 or 1
	local bestTs = SeasonalEvents.updatedAt[bestKey] or 0
	for i = 2, #activeKeys do
		local k = activeKeys[i]
		local priority = (SeasonalEvents.modes[k] == "forced_on") and 2 or 1
		local ts = SeasonalEvents.updatedAt[k] or 0
		if priority > bestPriority or (priority == bestPriority and ts > bestTs) then
			bestKey = k
			bestPriority = priority
			bestTs = ts
		end
	end
	return bestKey
end

function SeasonalEvents.isEventActive(key)
	return SeasonalEvents.getActiveEventKey() == key
end

function SeasonalEvents.getExpMultiplier()
	local activeKey = SeasonalEvents.getActiveEventKey()
	if not activeKey then
		return 1
	end
	return 1 + (SeasonalEvents.events[activeKey].xpBonusPercent / 100)
end

function SeasonalEvents.playEffectForAll(effectId)
	local players = Game.getPlayers()
	for i = 1, #players do
		local p = players[i]
		if p then
			p:getPosition():sendMagicEffect(effectId)
		end
	end
end

-- ============================================================
-- Mundo: decoração FIXA por cidade (dados em seasonal_layouts.lua,
-- gerado a partir do mapa real por scripts/seasonal/generate_layouts.py)
-- Tudo é aplicado/removido em lotes para não travar o servidor.
-- ============================================================

local SPAN_BATCH = 400

local function runInBatches(fn, onDone)
	local world = SeasonalEvents.world
	local token = world.token
	local co = coroutine.create(fn)

	local function resume()
		if world.token ~= token then
			return
		end
		local ok, err = coroutine.resume(co)
		if not ok then
			print("[SeasonalEvents] erro no processamento em lote: " .. tostring(err))
			world.busy = false
			return
		end
		if coroutine.status(co) == "dead" then
			if onDone then
				onDone()
			end
		else
			addEvent(resume, 120)
		end
	end
	resume()
end

local function makeTicker()
	local ops = 0
	return function(cost)
		ops = ops + (cost or 1)
		if ops >= SPAN_BATCH then
			ops = 0
			coroutine.yield()
		end
	end
end

local function hasDecorItem(tile, itemId)
	local items = tile and tile:getItems()
	if not items then
		return false
	end
	for i = 1, #items do
		local it = items[i]
		if it:getId() == itemId and it:getActionId() == SeasonalEvents.DECOR_ACTION_ID then
			return true
		end
	end
	return false
end

local function removeDecorItem(pos, itemId)
	local tile = Tile(pos)
	if not tile then
		return
	end
	local items = tile:getItems()
	if not items then
		return
	end
	for i = #items, 1, -1 do
		local it = items[i]
		if it:getId() == itemId and it:getActionId() == SeasonalEvents.DECOR_ACTION_ID then
			it:remove()
		end
	end
end

function SeasonalEvents.applyWorld(key, onDone)
	local world = SeasonalEvents.world
	local layout = SeasonalLayouts and SeasonalLayouts[key]
	if not layout then
		world.busy = false
		if onDone then
			onDone()
		end
		return
	end

	world.emitters = {}
	world.npcIds = {}

	runInBatches(function()
		local tick = makeTicker()
		for _, city in pairs(layout) do
			-- 1) neve no chão (somente cidades de clima frio)
			for _, group in ipairs(city.snow) do
				local d = group.d
				for i = 1, #d, 3 do
					local y, x0, x1 = d[i], d[i + 1], d[i + 2]
					for x = x0, x1 do
						local pos = Position(x, y, group.z)
						local tile = Tile(pos)
						local ground = tile and tile:getGround()
						if ground and ground:getId() == group.orig then
							Game.createItem(SeasonalEvents.SNOW_GROUND_ID, 1, pos)
						end
						tick()
					end
				end
			end

			-- 2) enfeites (praças, entradas das casas)
			for _, it in ipairs(city.items) do
				local pos = Position(it[1], it[2], it[3])
				local tile = Tile(pos)
				if tile and tile:getGround() and not hasDecorItem(tile, it[4]) then
					local item = Game.createItem(it[4], 1, pos)
					if item then
						item:setActionId(SeasonalEvents.DECOR_ACTION_ID)
					end
				end
				tick(2)
			end

			-- 3) NPCs temáticos na praça principal
			for _, n in ipairs(city.npcs) do
				local pos = Position(n[2], n[3], n[4])
				local npc = Game.createNpc(n[1], pos, false, true)
				if npc then
					npc:setMasterPos(pos)
					world.npcIds[#world.npcIds + 1] = npc:getId()
					pos:sendMagicEffect(CONST_ME_TELEPORT)
				end
				tick(2)
			end

			-- 4) pontos de efeito (brilho da árvore / fogos), fixos por praça
			for _, e in ipairs(city.emit) do
				world.emitters[#world.emitters + 1] = { x = e[1], y = e[2], z = e[3], role = e[4] }
			end
		end
	end, function()
		world.applied = key
		world.busy = false
		print(string.format("[SeasonalEvents] Decoração '%s' aplicada às cidades.", key))
		if onDone then
			onDone()
		end
	end)
end

function SeasonalEvents.clearWorld(key, onDone)
	local world = SeasonalEvents.world
	local layout = SeasonalLayouts and SeasonalLayouts[key]
	world.emitters = {}

	for i = 1, #world.npcIds do
		local npc = Npc(world.npcIds[i])
		if npc then
			npc:getPosition():sendMagicEffect(CONST_ME_POFF)
			npc:remove()
		end
	end
	world.npcIds = {}

	if not layout then
		if onDone then
			onDone()
		end
		return
	end

	runInBatches(function()
		local tick = makeTicker()
		for _, city in pairs(layout) do
			for _, it in ipairs(city.items) do
				removeDecorItem(Position(it[1], it[2], it[3]), it[4])
				tick(2)
			end
			for _, group in ipairs(city.snow) do
				local d = group.d
				for i = 1, #d, 3 do
					local y, x0, x1 = d[i], d[i + 1], d[i + 2]
					for x = x0, x1 do
						local pos = Position(x, y, group.z)
						local tile = Tile(pos)
						local ground = tile and tile:getGround()
						if ground and ground:getId() == SeasonalEvents.SNOW_GROUND_ID then
							Game.createItem(group.orig, 1, pos)
						end
						tick()
					end
				end
			end
		end
	end, function()
		print(string.format("[SeasonalEvents] Decoração '%s' removida das cidades.", key))
		if onDone then
			onDone()
		end
	end)
end

function SeasonalEvents.syncWorld()
	local world = SeasonalEvents.world
	if world.busy then
		return
	end

	local desired = SeasonalEvents.getActiveEventKey()
	if desired == world.applied then
		return
	end

	world.busy = true
	world.token = world.token + 1

	local function applyDesired()
		if desired then
			SeasonalEvents.applyWorld(desired)
		else
			world.busy = false
		end
	end

	if world.applied then
		local old = world.applied
		SeasonalEvents.clearWorld(old, function()
			world.applied = nil
			applyDesired()
		end)
	else
		applyDesired()
	end
end

-- Efeitos ambientais: SOMENTE em pontos fixos das praças e só quando há jogador por perto.
local FIREWORKS = { CONST_ME_FIREWORK_YELLOW, CONST_ME_FIREWORK_RED, CONST_ME_FIREWORK_BLUE }

function SeasonalEvents.runAtmosphereTick()
	local world = SeasonalEvents.world
	local key = world.applied
	if not key or world.busy or #world.emitters == 0 then
		return
	end

	world.tick = world.tick + 1
	local n = world.tick

	for i = 1, #world.emitters do
		local e = world.emitters[i]
		local fire = false
		local effect
		if key == "christmas" then
			-- brilho de presentes na árvore da praça a cada ~6s (defasado por praça)
			if e.role == 0 and (n + i) % 3 == 0 then
				fire = true
				effect = CONST_ME_GIFT_WRAPS
			end
		else
			-- Ano Novo: o centro abre a sequência e os cantos respondem em seguida
			if e.role == 0 and (n + i) % 6 == 0 then
				fire = true
				effect = FIREWORKS[(math.floor(n / 6) + i) % 3 + 1]
			elseif e.role == 1 and (n + i) % 6 == 2 then
				fire = true
				effect = FIREWORKS[(math.floor(n / 6) + i + 1) % 3 + 1]
			end
		end

		if fire then
			local pos = Position(e.x, e.y, e.z)
			local spectators = Game.getSpectators(pos, false, true, 11, 11, 8, 8)
			if spectators and #spectators > 0 then
				pos:sendMagicEffect(effect)
			end
		end
	end
end

-- ============================================================
-- Poll (a cada 10s via SystemControlPoll)
-- ============================================================

function SeasonalEvents.poll()
	SeasonalEvents.reload()

	if not SeasonalEvents.initialized then
		for key, _ in pairs(SeasonalEvents.events) do
			SeasonalEvents.lastActiveState[key] = SeasonalEvents.isEventActive(key)
		end
		SeasonalEvents.initialized = true
		SeasonalEvents.syncWorld()
		return
	end

	for key, ev in pairs(SeasonalEvents.events) do
		local nowActive = SeasonalEvents.isEventActive(key)
		local wasActive = SeasonalEvents.lastActiveState[key] == true

		if nowActive ~= wasActive then
			SeasonalEvents.lastActiveState[key] = nowActive
			if nowActive then
				Game.broadcastMessage(ev.startBroadcast, MESSAGE_STATUS_WARNING)
			else
				Game.broadcastMessage(ev.endBroadcast, MESSAGE_STATUS_WARNING)
			end
		end
	end

	SeasonalEvents.syncWorld()

	-- Lembrete a cada 30 minutos enquanto houver evento ativo
	local activeKey = SeasonalEvents.getActiveEventKey()
	if activeKey and (os.time() - SeasonalEvents.lastAmbientAt) >= 1800 then
		SeasonalEvents.lastAmbientAt = os.time()
		local ev = SeasonalEvents.events[activeKey]
		Game.broadcastMessage(
			string.format("[%s] Evento Sazonal ativo! (+%d%% XP) Use %s para resgatar sua recompensa diária!", string.upper(ev.shortName), ev.xpBonusPercent, ev.command),
			MESSAGE_EVENT_ADVANCE
		)
	end
end

-- ============================================================
-- Recompensas diárias / login
-- ============================================================

local SKIP_CONTAINER_IDS = {
	[26377] = true, -- Gold Pouch
	[26052] = true  -- Store Inbox
}

local function collectReachableContainers(container, out)
	if not container or not container:isContainer() then
		return
	end
	if SKIP_CONTAINER_IDS[container:getId()] then
		return
	end
	out[#out + 1] = container
	local size = container:getSize()
	for i = 0, size - 1 do
		local child = container:getItem(i)
		if child and child:isContainer() then
			collectReachableContainers(child, out)
		end
	end
end

local function addSingleItemToContainers(containers, itemId, count)
	for i = 1, #containers do
		local c = containers[i]
		if c:getEmptySlots(false) > 0 then
			local item = c:addItem(itemId, count)
			if item then
				return true
			end
		end
	end
	return false
end

function SeasonalEvents.claimDailyGift(player, key)
	local ev = SeasonalEvents.events[key]
	if not ev then
		return false, "Evento inválido."
	end

	if not SeasonalEvents.isEventActive(key) then
		return false, string.format("O %s não está ativo no momento.", ev.name)
	end

	local todayCode = SeasonalEvents.getTodayCode()
	local lastClaim = player:getStorageValue(ev.storageDaily)
	if lastClaim >= todayCode then
		return false, string.format("Você já resgatou sua recompensa diária do %s hoje! Volte amanhã.", ev.name)
	end

	local backpack = player:getSlotItem(CONST_SLOT_BACKPACK)
	if not backpack or not backpack:isContainer() then
		return false, string.format("Equipe uma mochila para receber sua recompensa do %s e digite %s.", ev.name, ev.command)
	end

	local containers = {}
	collectReachableContainers(backpack, containers)

	local emptySlots = 0
	for i = 1, #containers do
		emptySlots = emptySlots + containers[i]:getEmptySlots(false)
	end

	local totalWeight = 0
	local neededSlots = 0
	for i = 1, #ev.rewards do
		local r = ev.rewards[i]
		local itType = ItemType(r.id)
		totalWeight = totalWeight + (itType and itType:getWeight(r.count) or 0)
		if itType and itType:isStackable() then
			neededSlots = neededSlots + math.max(1, math.ceil(r.count / 100))
		else
			neededSlots = neededSlots + r.count
		end
	end

	local GIFT_BACKPACK_ID = 2000 -- Red Backpack (usado se houver 1 espaço livre, mas menos que neededSlots)
	local giftBpType = ItemType(GIFT_BACKPACK_ID)
	local giftBpWeight = giftBpType and giftBpType:getWeight(1) or 1800
	local useGiftBackpack = (emptySlots >= 1 and emptySlots < neededSlots and neededSlots <= 20 and player:getFreeCapacity() >= (totalWeight + giftBpWeight))

	if not useGiftBackpack then
		if player:getFreeCapacity() < totalWeight then
			return false, string.format(
				"Capacidade insuficiente para receber a recompensa do %s (necessário: %.2f oz). Libere peso e digite %s.",
				ev.name, totalWeight / 100, ev.command
			)
		end

		if emptySlots < neededSlots then
			return false, string.format(
				"Sua mochila está cheia! Libere pelo menos %d espaços livres e digite %s para resgatar seu presente.",
				neededSlots, ev.command
			)
		end
	end

	local targetContainers = containers
	local giftBackpack = nil
	if useGiftBackpack then
		for i = 1, #containers do
			local c = containers[i]
			if c:getEmptySlots(false) > 0 then
				giftBackpack = c:addItem(GIFT_BACKPACK_ID, 1)
				if giftBackpack then
					break
				end
			end
		end
		if not giftBackpack then
			return false, string.format(
				"Sua mochila está cheia! Libere pelo menos %d espaços livres e digite %s para resgatar seu presente.",
				neededSlots, ev.command
			)
		end
		targetContainers = { giftBackpack }
	end

	local deliveredEntries = {}
	local deliveredNames = {}
	for i = 1, #ev.rewards do
		local r = ev.rewards[i]
		local itType = ItemType(r.id)
		local isStackable = itType and itType:isStackable()
		local ok = true
		if isStackable then
			local remaining = r.count
			while remaining > 0 do
				local chunk = math.min(100, remaining)
				if not addSingleItemToContainers(targetContainers, r.id, chunk) then
					ok = false
					break
				end
				deliveredEntries[#deliveredEntries + 1] = { id = r.id, count = chunk }
				remaining = remaining - chunk
			end
		else
			for _ = 1, r.count do
				if not addSingleItemToContainers(targetContainers, r.id, 1) then
					ok = false
					break
				end
				deliveredEntries[#deliveredEntries + 1] = { id = r.id, count = 1 }
			end
		end

		if not ok then
			if giftBackpack then
				giftBackpack:remove()
			else
				for j = #deliveredEntries, 1, -1 do
					local d = deliveredEntries[j]
					player:removeItem(d.id, d.count, -1, true)
				end
			end
			return false, string.format(
				"Não foi possível colocar toda a recompensa na sua mochila. Libere espaço e digite %s.",
				ev.command
			)
		end

		deliveredNames[#deliveredNames + 1] = string.format("%dx %s", r.count, r.name)
	end

	player:setStorageValue(ev.storageDaily, todayCode)
	player:save()
	player:getPosition():sendMagicEffect(ev.effect)
	player:getPosition():sendMagicEffect(ev.secondaryEffect)

	local rewardList = table.concat(deliveredNames, ", ")
	player:sendTextMessage(
		MESSAGE_EVENT_ADVANCE,
		string.format("[%s] Você recebeu sua recompensa diária: %s!", ev.name, rewardList)
	)
	return true, rewardList
end

function SeasonalEvents.onPlayerLogin(player)
	local activeKey = SeasonalEvents.getActiveEventKey()
	if not activeKey then
		return
	end

	local ev = SeasonalEvents.events[activeKey]
	player:sendTextMessage(MESSAGE_STATUS_CONSOLE_ORANGE, ev.loginMessage)
	player:getPosition():sendMagicEffect(ev.effect)

	local todayCode = SeasonalEvents.getTodayCode()
	if player:getStorageValue(ev.storageDaily) < todayCode then
		local playerId = player:getId()
		-- Aguarda outros scripts de onLogin (ex.: FirstItems) entregarem a mochila inicial
		addEvent(function()
			local p = Player(playerId)
			if not p or not SeasonalEvents.isEventActive(activeKey) then
				return
			end
			if p:getStorageValue(ev.storageDaily) < SeasonalEvents.getTodayCode() then
				local ok, msg = SeasonalEvents.claimDailyGift(p, activeKey)
				if not ok and msg then
					p:sendTextMessage(MESSAGE_STATUS_SMALL, msg)
				end
			end
		end, 150)
	end
end
