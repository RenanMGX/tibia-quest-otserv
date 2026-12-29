SystemToggles = SystemToggles or {}

SystemToggles.defaults = {
	autoloot = true,
	reward_chest = true,
	daily_reward = true,
	task_system = true,
	progression_contracts = true,
	party_finder = true,
	coin_converter = true,
	online_lottery = true,
	happy_hour = true
}

SystemToggles.cache = SystemToggles.cache or {}
SystemToggles.restartScheduled = SystemToggles.restartScheduled or false

function SystemToggles.ensureSchema()
	db.query([[
		CREATE TABLE IF NOT EXISTS `server_features` (
			`feature_key` VARCHAR(64) NOT NULL,
			`enabled` TINYINT(1) NOT NULL DEFAULT 1,
			`updated_by` VARCHAR(64) NOT NULL DEFAULT '',
			`updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
			PRIMARY KEY (`feature_key`)
		) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
	]])

	db.query([[
		CREATE TABLE IF NOT EXISTS `server_control_requests` (
			`id` INT NOT NULL AUTO_INCREMENT,
			`action` VARCHAR(32) NOT NULL,
			`payload` TEXT NULL,
			`requested_by` VARCHAR(64) NOT NULL DEFAULT '',
			`status` VARCHAR(16) NOT NULL DEFAULT 'pending',
			`requested_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
			`processed_at` TIMESTAMP NULL DEFAULT NULL,
			PRIMARY KEY (`id`),
			KEY `idx_status` (`status`)
		) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
	]])

	local colCheck = db.storeQuery("SHOW COLUMNS FROM `server_control_requests` LIKE 'payload';")
	if colCheck == false then
		db.query("ALTER TABLE `server_control_requests` ADD COLUMN `payload` TEXT NULL AFTER `action`;")
	else
		result.free(colCheck)
	end

	-- Garante que a coluna count suporte cargas > 32767 (ex.: itens de treinamento 16h com 57.600 cargas)
	for _, tbl in ipairs({ "player_items", "player_depotitems", "player_inboxitems", "player_rewards" }) do
		local colInfo = db.storeQuery(string.format(
			"SELECT `DATA_TYPE`, `COLUMN_TYPE` FROM `INFORMATION_SCHEMA`.`COLUMNS` WHERE `TABLE_SCHEMA` = DATABASE() AND `TABLE_NAME` = '%s' AND `COLUMN_NAME` = 'count' LIMIT 1;",
			tbl
		))
		if colInfo ~= false then
			local dType = result.getDataString(colInfo, "DATA_TYPE"):lower()
			local cType = result.getDataString(colInfo, "COLUMN_TYPE"):lower()
			result.free(colInfo)
			if dType == "smallint" or dType == "tinyint" or not cType:find("unsigned", 1, true) then
				db.query(string.format("ALTER TABLE `%s` MODIFY COLUMN `count` INT UNSIGNED NOT NULL DEFAULT 0;", tbl))
				print(string.format("[SystemToggles] Migrated `%s`.`count` to INT UNSIGNED (supports >32767 charges).", tbl))
			end
		end
	end

	-- Garante que itemtype suporte IDs > 32767 (itens 36064+ falhavam no INSERT estrito e o save inteiro do player sofria rollback)
	for _, tbl in ipairs({ "player_items", "player_depotitems", "player_inboxitems", "player_rewards" }) do
		local typeInfo = db.storeQuery(string.format(
			"SELECT `COLUMN_TYPE` FROM `INFORMATION_SCHEMA`.`COLUMNS` WHERE `TABLE_SCHEMA` = DATABASE() AND `TABLE_NAME` = '%s' AND `COLUMN_NAME` = 'itemtype' LIMIT 1;",
			tbl
		))
		if typeInfo ~= false then
			local cType = result.getDataString(typeInfo, "COLUMN_TYPE"):lower()
			result.free(typeInfo)
			if not cType:find("unsigned", 1, true) then
				db.query(string.format("ALTER TABLE `%s` MODIFY COLUMN `itemtype` SMALLINT UNSIGNED NOT NULL DEFAULT 0;", tbl))
				print(string.format("[SystemToggles] Migrated `%s`.`itemtype` to SMALLINT UNSIGNED (supports IDs > 32767).", tbl))
			end
		end
	end

	-- Garante que players.manaspent suporte valores uint64 (BIGINT UNSIGNED) para MLs altos (ex.: Knight ML 16+)
	local manaSpentInfo = db.storeQuery(
		"SELECT `DATA_TYPE`, `COLUMN_TYPE` FROM `INFORMATION_SCHEMA`.`COLUMNS` WHERE `TABLE_SCHEMA` = DATABASE() AND `TABLE_NAME` = 'players' AND `COLUMN_NAME` = 'manaspent' LIMIT 1;"
	)
	if manaSpentInfo ~= false then
		local dType = result.getDataString(manaSpentInfo, "DATA_TYPE"):lower()
		local cType = result.getDataString(manaSpentInfo, "COLUMN_TYPE"):lower()
		result.free(manaSpentInfo)
		if dType ~= "bigint" or not cType:find("unsigned", 1, true) then
			db.query("ALTER TABLE `players` MODIFY COLUMN `manaspent` BIGINT(20) UNSIGNED NOT NULL DEFAULT 0;")
			print("[SystemToggles] Migrated `players`.`manaspent` to BIGINT(20) UNSIGNED.")
		end
	end

	for key, defaultVal in pairs(SystemToggles.defaults) do
		db.query(string.format(
			"INSERT IGNORE INTO `server_features` (`feature_key`, `enabled`, `updated_by`) VALUES (%s, %d, 'system');",
			db.escapeString(key),
			defaultVal and 1 or 0
		))
	end
end

function SystemToggles.reload()
	local resultId = db.storeQuery("SELECT `feature_key`, `enabled` FROM `server_features`;")
	if resultId ~= false then
		repeat
			local key = result.getDataString(resultId, "feature_key")
			local enabled = result.getDataInt(resultId, "enabled") == 1
			SystemToggles.cache[key] = enabled
		until not result.next(resultId)
		result.free(resultId)
	end
end

function SystemToggles.isEnabled(key)
	local val = SystemToggles.cache[key]
	if val ~= nil then
		return val
	end
	return SystemToggles.defaults[key] ~= false
end

local function splitPipe(str)
	local out = {}
	local start = 1
	while true do
		local pos = str:find('|', start, true)
		if not pos then
			out[#out + 1] = str:sub(start)
			break
		end
		out[#out + 1] = str:sub(start, pos - 1)
		start = pos + 1
	end
	return out
end

local LEVEL_MILESTONES = {
	[8]   = { storage = 99963, money = 1000,  msg = '1.000 gold no banco por alcancar o nivel 8' },
	[40]  = { storage = 99964, money = 5000,  msg = '5.000 gold no banco por alcancar o nivel 40' },
	[50]  = { storage = 99965, money = 5000,  msg = '5.000 gold no banco por alcancar o nivel 50' },
	[75]  = { storage = 99966, money = 7500,  msg = '7.500 gold no banco por alcancar o nivel 75' },
	[100] = { storage = 99969, money = 20000, msg = '20.000 gold no banco por alcancar o nivel 100' },
	[150] = { storage = 99970, itemId = 5942, msg = '1x Blessed Wooden Stake por alcancar o nivel 150' },
	[200] = { storage = 99971, itemId = 2195, msg = '1x Boots of Haste por alcancar o nivel 200' }
}

local function handleTriggerPlayerEvent(payload, requestedBy)
	local parts = splitPipe(payload)
	local eventType = (parts[1] or ''):lower()
	local targetName = parts[2] or ''
	if targetName == '' then
		return
	end

	local target = Player(targetName)
	if not target then
		return
	end

	if eventType == 'lottery' then
		local prizeMode = (parts[3] or 'random'):lower()
		local doBroadcast = (parts[4] == '1')
		local mysteryBoxId = (WorldEvents and WorldEvents.mysteryBoxId) or 9074
		local tokenId = (WorldEvents and WorldEvents.tokenId) or 21399
		local prizeId
		if prizeMode == 'mystery_box' then
			prizeId = mysteryBoxId
		elseif prizeMode == 'token' then
			prizeId = tokenId
		else
			prizeId = (math.random(1, 2) == 1) and mysteryBoxId or tokenId
		end
		local prizeName = (prizeId == mysteryBoxId) and '1x Mystery Box' or '1x Golden Raid Token'

		if RewardConfirm then
			RewardConfirm.enqueue(target, {
				uniqueKey = 'admin_lottery_' .. os.time() .. '_' .. math.random(100, 999),
				source = 'lottery',
				title = 'Loteria Online',
				desc = 'Premio: ' .. prizeName,
				ttlSeconds = 180,
				items = { { prizeId, 1 } }
			})
		else
			target:addItem(prizeId, 1)
			target:sendTextMessage(MESSAGE_EVENT_ADVANCE, '[LOTERIA ONLINE] Voce ganhou ' .. prizeName .. '!')
		end

		if doBroadcast then
			Game.broadcastMessage(
				string.format('[LOTERIA ONLINE] %s foi sorteado(a) (%s) e tem 3 minutos para confirmar na tela!', target:getName(), prizeName),
				MESSAGE_STATUS_WARNING
			)
		end

	elseif eventType == 'level_milestone' then
		local lvl = tonumber(parts[3]) or 0
		local force = (parts[4] == '1')
		local m = LEVEL_MILESTONES[lvl]
		if not m then
			return
		end
		if force then
			target:setStorageValue(m.storage, -1)
		elseif target:getStorageValue(m.storage) == 1 then
			target:sendTextMessage(MESSAGE_STATUS_CONSOLE_BLUE, string.format('[Recompensa de Nivel] O marco de nivel %d ja havia sido resgatado.', lvl))
			return
		end

		if RewardConfirm then
			RewardConfirm.enqueue(target, {
				uniqueKey = force and ('admin_level_' .. lvl .. '_' .. os.time()) or ('level_' .. lvl),
				source = 'level_milestone',
				title = 'Recompensa de Nivel ' .. lvl,
				desc = m.msg,
				gold = m.money or 0,
				items = m.itemId and { { m.itemId, 1 } } or nil,
				storageToMark = force and 0 or m.storage
			})
		else
			if m.money then
				target:setBankBalance(target:getBankBalance() + m.money)
			elseif m.itemId then
				target:addItem(m.itemId, 1)
			end
			if not force then
				target:setStorageValue(m.storage, 1)
			end
			target:sendTextMessage(MESSAGE_EVENT_ADVANCE, '[Recompensa de Nivel] ' .. m.msg)
		end

	elseif eventType == 'custom_reward_afk' then
		local gold = math.max(0, tonumber(parts[3]) or 0)
		local itemId = math.max(0, tonumber(parts[4]) or 0)
		local itemCount = math.max(1, tonumber(parts[5]) or 1)
		local title = (parts[6] and parts[6] ~= '') and parts[6] or 'Premio Administrativo'
		if gold <= 0 and itemId <= 0 then
			return
		end

		local descParts = {}
		if gold > 0 then
			descParts[#descParts + 1] = string.format('%d gold no banco', gold)
		end
		if itemId > 0 then
			local it = ItemType(itemId)
			local itName = (it and it:getName() ~= '') and it:getName() or ('Item #' .. itemId)
			descParts[#descParts + 1] = string.format('%dx %s', itemCount, itName)
		end

		if RewardConfirm then
			RewardConfirm.enqueue(target, {
				uniqueKey = 'admin_custom_' .. os.time() .. '_' .. math.random(100, 999),
				source = 'admin_event',
				title = title,
				desc = table.concat(descParts, ', '),
				ttlSeconds = 300,
				gold = gold,
				items = itemId > 0 and { { itemId, itemCount } } or nil
			})
		end

	elseif eventType == 'daily_open' then
		local resetToday = (parts[3] == '1')
		if DailyReward then
			if resetToday and DailyReward.config and DailyReward.config.storages then
				target:setStorageValue(DailyReward.config.storages.lastClaimDay, -1)
				target:sendTextMessage(MESSAGE_EVENT_ADVANCE, '[Daily Reward] Seu resgate diario foi liberado pela administracao!')
			end
			DailyReward.openWindow(target)
		end

	elseif eventType == 'xp_boost' then
		local pct = math.max(5, math.min(500, tonumber(parts[3]) or 30))
		local mins = math.max(1, math.min(1440, tonumber(parts[4]) or 60))
		if DailyReward and DailyReward.config and DailyReward.config.storages then
			local s = DailyReward.config.storages
			local now = os.time()
			local curUntil = math.max(now, target:getStorageValue(s.xpBoostUntil))
			local curPct = (curUntil > now) and math.max(0, target:getStorageValue(s.xpBoostPercent)) or 0
			target:setStorageValue(s.xpBoostUntil, curUntil + (mins * 60))
			target:setStorageValue(s.xpBoostPercent, math.max(curPct, pct))
			target:getPosition():sendMagicEffect(CONST_ME_FIREWORK_YELLOW)
			target:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format('[BONUS ADMIN] Voce recebeu +%d%% de XP Boost por %d minuto(s)!', pct, mins))
		end

	elseif eventType == 'skill_boost' then
		local pct = math.max(5, math.min(500, tonumber(parts[3]) or 20))
		local mins = math.max(1, math.min(1440, tonumber(parts[4]) or 60))
		if DailyReward and DailyReward.config and DailyReward.config.storages then
			local s = DailyReward.config.storages
			local now = os.time()
			local curUntil = math.max(now, target:getStorageValue(s.skillBoostUntil))
			local curPct = (curUntil > now) and math.max(0, target:getStorageValue(s.skillBoostPercent)) or 0
			target:setStorageValue(s.skillBoostUntil, curUntil + (mins * 60))
			target:setStorageValue(s.skillBoostPercent, math.max(curPct, pct))
			target:getPosition():sendMagicEffect(CONST_ME_FIREWORK_BLUE)
			target:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format('[BONUS ADMIN] Voce recebeu +%d%% de Skill/ML Boost por %d minuto(s)!', pct, mins))
		end
	end
end


local function resolveInventoryTargetSid(guid, origPid, origSid, oldType)
	local candidates = {}
	if origSid > 0 and oldType > 0 then
		candidates[#candidates + 1] = string.format(
			"SELECT `sid` FROM `player_items` WHERE `player_id` = %d AND `sid` = %d AND `itemtype` = %d LIMIT 1;",
			guid, origSid, oldType
		)
	end
	if origPid >= 1 and origPid <= 11 and oldType > 0 then
		candidates[#candidates + 1] = string.format(
			"SELECT `sid` FROM `player_items` WHERE `player_id` = %d AND `pid` = %d AND `itemtype` = %d ORDER BY `sid` ASC LIMIT 1;",
			guid, origPid, oldType
		)
	end
	if origPid >= 100 and oldType > 0 then
		candidates[#candidates + 1] = string.format(
			"SELECT `sid` FROM `player_items` WHERE `player_id` = %d AND `pid` >= 100 AND `itemtype` = %d ORDER BY `sid` ASC LIMIT 1;",
			guid, oldType
		)
	end
	if origSid > 0 then
		candidates[#candidates + 1] = string.format(
			"SELECT `sid` FROM `player_items` WHERE `player_id` = %d AND `sid` = %d LIMIT 1;",
			guid, origSid
		)
	end

	for i = 1, #candidates do
		local res = db.storeQuery(candidates[i])
		if res ~= false then
			local sid = result.getDataInt(res, "sid")
			result.free(res)
			if sid and sid > 0 then
				return sid
			end
		end
	end
	return nil
end

local function collectChildSids(guid, rootSid)
	local allSids = { rootSid }
	local seen = { [rootSid] = true }
	local frontier = { rootSid }

	while #frontier > 0 do
		local inParts = {}
		for i = 1, #frontier do
			inParts[#inParts + 1] = tostring(frontier[i])
		end
		local nextFrontier = {}
		local q = string.format(
			"SELECT `sid` FROM `player_items` WHERE `player_id` = %d AND `pid` IN (%s);",
			guid, table.concat(inParts, ",")
		)
		local res = db.storeQuery(q)
		if res ~= false then
			repeat
				local childSid = result.getDataInt(res, "sid")
				if childSid and childSid > 0 and not seen[childSid] then
					seen[childSid] = true
					allSids[#allSids + 1] = childSid
					nextFrontier[#nextFrontier + 1] = childSid
				end
			until not result.next(res)
			result.free(res)
		end
		frontier = nextFrontier
	end

	return allSids
end

local function executeInventorySqlOp(op, guid, playerName, origPid, origSid, oldType, newType, newCount, clearAttrs, requestedBy, attempt)
	local stillOnline = Player(guid)
	if not stillOnline and playerName ~= "" then
		stillOnline = Player(playerName)
	end
	if stillOnline then
		stillOnline:remove()
		if (attempt or 1) < 4 then
			addEvent(executeInventorySqlOp, 250, op, guid, playerName, origPid, origSid, oldType, newType, newCount, clearAttrs, requestedBy, (attempt or 1) + 1)
			return
		end
	end

	local targetSid = resolveInventoryTargetSid(guid, origPid, origSid, oldType)
	if not targetSid then
		print(string.format("[AdminInventory] Item nao encontrado em player_items para GUID %d (%s): pid=%d sid=%d itemtype=%d", guid, playerName, origPid, origSid, oldType))
		return
	end

	if op == "delete" then
		local sids = collectChildSids(guid, targetSid)
		local idStr = {}
		for i = 1, #sids do
			idStr[#idStr + 1] = tostring(sids[i])
		end
		db.query(string.format(
			"DELETE FROM `player_items` WHERE `player_id` = %d AND `sid` IN (%s);",
			guid, table.concat(idStr, ",")
		))
		print(string.format("[AdminInventory] Removido item sid=%d (%d registro(s)) do GUID %d (%s) por '%s'.", targetSid, #sids, guid, playerName, tostring(requestedBy or "Admin")))
	elseif op == "edit" then
		local safeNewType = math.max(100, tonumber(newType) or oldType)
		local safeCount = math.max(1, math.min(65535, tonumber(newCount) or 1))
		if clearAttrs == 1 or safeNewType ~= oldType then
			db.query(string.format(
				"UPDATE `player_items` SET `itemtype` = %d, `count` = %d, `attributes` = '' WHERE `player_id` = %d AND `sid` = %d;",
				safeNewType, safeCount, guid, targetSid
			))
		else
			db.query(string.format(
				"UPDATE `player_items` SET `count` = %d WHERE `player_id` = %d AND `sid` = %d;",
				safeCount, guid, targetSid
			))
		end
		print(string.format("[AdminInventory] Editado item sid=%d do GUID %d (%s) para itemtype=%d count=%d clearAttrs=%d por '%s'.", targetSid, guid, playerName, safeNewType, safeCount, clearAttrs, tostring(requestedBy or "Admin")))
	end
end

local function handleInventoryOp(payload, requestedBy)
	local parts = splitPipe(payload)
	local op = (parts[1] or ""):lower()
	local guid = tonumber(parts[2]) or 0
	local playerName = parts[3] or ""
	local origPid = tonumber(parts[4]) or 0
	local origSid = tonumber(parts[5]) or 0
	local oldType = tonumber(parts[6]) or 0
	local newType = tonumber(parts[7]) or oldType
	local newCount = tonumber(parts[8]) or 1
	local clearAttrs = tonumber(parts[9]) or 0

	if guid <= 0 or (op ~= "delete" and op ~= "edit") then
		return
	end

	local target = Player(guid)
	if not target and playerName ~= "" then
		target = Player(playerName)
	end

	if target then
		target:remove()
		addEvent(executeInventorySqlOp, 250, op, guid, playerName, origPid, origSid, oldType, newType, newCount, clearAttrs, requestedBy, 1)
	else
		executeInventorySqlOp(op, guid, playerName, origPid, origSid, oldType, newType, newCount, clearAttrs, requestedBy, 1)
	end
end

function SystemToggles.pollControl()
	SystemToggles.reload()

	if SystemToggles.restartScheduled then
		return
	end

	local resultId = db.storeQuery("SELECT `id`, `action`, COALESCE(`payload`, '') AS `payload`, `requested_by` FROM `server_control_requests` WHERE `status` = 'pending' ORDER BY `id` ASC LIMIT 10;")
	if resultId == false then
		return
	end

	local requests = {}
	repeat
		requests[#requests + 1] = {
			id = result.getDataInt(resultId, "id"),
			action = result.getDataString(resultId, "action"),
			payload = result.getDataString(resultId, "payload"),
			requestedBy = result.getDataString(resultId, "requested_by")
		}
	until not result.next(resultId)
	result.free(resultId)

	for _, req in ipairs(requests) do
		if SystemToggles.restartScheduled then
			break
		end

		local reqId = req.id
		local action = req.action
		local payload = req.payload
		local requestedBy = req.requestedBy

		db.query(string.format(
			"UPDATE `server_control_requests` SET `status` = 'done', `processed_at` = NOW() WHERE `id` = %d;",
			reqId
		))

		if action == "restart" then
			SystemToggles.restartScheduled = true
			Game.broadcastMessage(
				string.format("[SERVIDOR] Reinicialização solicitada pelo painel administrativo (%s). O servidor será salvo e reiniciado em 10 segundos!", requestedBy ~= "" and requestedBy or "Admin"),
				MESSAGE_STATUS_WARNING
			)
			addEvent(function()
				saveServer()
				Game.setGameState(GAME_STATE_SHUTDOWN)
			end, 10000)
		elseif action == "reload_toggles" then
			SystemToggles.reload()
		elseif action == "kick" and payload ~= "" then
			local target = Player(payload)
			if target then
				target:remove()
			end
		elseif action == "broadcast" and payload ~= "" then
			Game.broadcastMessage(payload, MESSAGE_STATUS_WARNING)
		elseif action == "save" then
			saveServer()
		elseif action == "clean" then
			cleanMap()
		elseif action == "reload_all" then
			Game.reload(RELOAD_TYPE_ALL)
		elseif action == "reload_type" and payload ~= "" then
			local reloadMap = {
				all = RELOAD_TYPE_ALL,
				actions = RELOAD_TYPE_ACTIONS,
				chat = RELOAD_TYPE_CHAT,
				config = RELOAD_TYPE_CONFIG,
				creaturescripts = RELOAD_TYPE_CREATURESCRIPTS,
				events = RELOAD_TYPE_EVENTS,
				global = RELOAD_TYPE_GLOBAL,
				globalevents = RELOAD_TYPE_GLOBALEVENTS,
				items = RELOAD_TYPE_ITEMS,
				monsters = RELOAD_TYPE_MONSTERS,
				modules = RELOAD_TYPE_MODULES,
				mounts = RELOAD_TYPE_MOUNTS,
				movements = RELOAD_TYPE_MOVEMENTS,
				npcs = RELOAD_TYPE_NPCS,
				quests = RELOAD_TYPE_QUESTS,
				raids = RELOAD_TYPE_RAIDS,
				spells = RELOAD_TYPE_SPELLS,
				talkactions = RELOAD_TYPE_TALKACTIONS,
				weapons = RELOAD_TYPE_WEAPONS
			}
			local targetType = reloadMap[payload:lower()]
			if targetType then
				Game.reload(targetType)
			end
		elseif action == "raid" and payload ~= "" then
			Game.startRaid(payload)
		elseif action == "trigger_player_event" and payload ~= "" then
			handleTriggerPlayerEvent(payload, requestedBy)
		elseif action == "sync_player_role" and payload ~= "" then
			if StaffRoles then
				local parts = splitPipe(payload)
				StaffRoles.applyOnlineSync(parts[1] or "", tonumber(parts[2]))
			end
		elseif action == "set_player_vocation" and payload ~= "" then
			if StaffRoles and StaffRoles.applyOnlineVocationSync then
				local parts = splitPipe(payload)
				StaffRoles.applyOnlineVocationSync(parts[1] or "", tonumber(parts[2]), requestedBy)
			end
		elseif action == "reset_super_promotion" and payload ~= "" then
			if SuperPromotions and SuperPromotions.adminResetPlayer then
				SuperPromotions.adminResetPlayer(payload, requestedBy)
			end
		elseif action == "save_player" and payload ~= "" then
			local target = Player(payload)
			if target then
				target:save()
			end
		elseif action == "inventory_op" and payload ~= "" then
			handleInventoryOp(payload, requestedBy)
		end
	end
end
