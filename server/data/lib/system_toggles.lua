SystemToggles = SystemToggles or {}

SystemToggles.defaults = {
	autoloot = true,
	reward_chest = true,
	daily_reward = true,
	task_system = true,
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
				string.format('[LOTERIA ONLINE] %s foi sorteado(a) (%s) e tem 3 minutos para confirmar com !confirmar!', target:getName(), prizeName),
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

function SystemToggles.pollControl()
	SystemToggles.reload()

	if SystemToggles.restartScheduled then
		return
	end

	local resultId = db.storeQuery("SELECT `id`, `action`, COALESCE(`payload`, '') AS `payload`, `requested_by` FROM `server_control_requests` WHERE `status` = 'pending' ORDER BY `id` ASC LIMIT 1;")
	if resultId == false then
		return
	end

	local reqId = result.getDataInt(resultId, "id")
	local action = result.getDataString(resultId, "action")
	local payload = result.getDataString(resultId, "payload")
	local requestedBy = result.getDataString(resultId, "requested_by")
	result.free(resultId)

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
	elseif action == "reset_super_promotion" and payload ~= "" then
		if SuperPromotions and SuperPromotions.adminResetPlayer then
			SuperPromotions.adminResetPlayer(payload, requestedBy)
		end
	end
end
