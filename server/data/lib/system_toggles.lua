SystemToggles = SystemToggles or {}

SystemToggles.defaults = {
	autoloot = true,
	reward_chest = true,
	daily_reward = true,
	task_system = true,
	party_finder = true,
	forge_system = true,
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
	end
end
