-- Hierarquia unificada de cargos (Jogo <-> Site <-> Banco de Dados)
StaffRoles = StaffRoles or {}

StaffRoles.PLAYER = 1
StaffRoles.TUTOR = 2
StaffRoles.SENIOR_TUTOR = 3
StaffRoles.GAMEMASTER = 4
StaffRoles.COMMUNITY_MANAGER = 5
StaffRoles.GOD = 6
StaffRoles.GOD_OWNER = 7

StaffRoles.LABELS = {
	[1] = "Player",
	[2] = "Tutor",
	[3] = "Senior Tutor",
	[4] = "Game Master",
	[5] = "Community Manager",
	[6] = "GOD",
	[7] = "GOD Owner"
}

StaffRoles.LEVEL_BY_KEY = {
	player = 1,
	tutor = 2,
	seniortutor = 3,
	senior_tutor = 3,
	gm = 4,
	gamemaster = 4,
	cm = 5,
	community_manager = 5,
	god = 6,
	owner = 7,
	god_owner = 7
}

StaffRoles.ACCOUNT_TYPE_BY_GROUP = {
	[1] = ACCOUNT_TYPE_NORMAL,
	[2] = ACCOUNT_TYPE_TUTOR,
	[3] = ACCOUNT_TYPE_SENIORTUTOR,
	[4] = ACCOUNT_TYPE_GAMEMASTER,
	[5] = ACCOUNT_TYPE_GAMEMASTER,
	[6] = ACCOUNT_TYPE_GOD,
	[7] = ACCOUNT_TYPE_GOD
}

function StaffRoles.getOwnerAccountName()
	local envOwner = os.getenv and os.getenv("ADMIN_OWNER_ACCOUNT_NAME") or nil
	if envOwner and envOwner ~= "" then
		return envOwner
	end
	return "admin"
end

function StaffRoles.getRole(player)
	if not player then
		return StaffRoles.PLAYER
	end
	local group = player:getGroup()
	local gid = group and group:getId() or StaffRoles.PLAYER
	if gid < StaffRoles.PLAYER then
		return StaffRoles.PLAYER
	end
	if gid > StaffRoles.GOD_OWNER then
		return StaffRoles.GOD_OWNER
	end
	return gid
end

function StaffRoles.getRoleName(playerOrGroupId)
	local gid = type(playerOrGroupId) == "number" and playerOrGroupId or StaffRoles.getRole(playerOrGroupId)
	return StaffRoles.LABELS[gid] or "Player"
end

function StaffRoles.hasRole(player, minGroupId)
	return StaffRoles.getRole(player) >= (minGroupId or StaffRoles.PLAYER)
end

function StaffRoles.isGodBypass(player)
	if not player or not player:isPlayer() then
		return false
	end
	local group = player:getGroup()
	if not group or not group:getAccess() then
		return false
	end
	return StaffRoles.hasRole(player, StaffRoles.GOD)
end

function StaffRoles.canActOnTarget(actor, target, allowEqual)
	if not actor or not target then
		return false
	end
	if actor:getId() == target:getId() then
		return true
	end
	local actorRole = StaffRoles.getRole(actor)
	local targetRole = StaffRoles.getRole(target)
	if targetRole >= StaffRoles.GOD_OWNER and actorRole < StaffRoles.GOD_OWNER then
		return false
	end
	if allowEqual then
		return actorRole >= targetRole
	end
	return actorRole > targetRole
end

function StaffRoles.isOwnerAccount(accountId)
	accountId = tonumber(accountId) or 0
	if accountId <= 0 then
		return false
	end
	local ownerName = StaffRoles.getOwnerAccountName():lower()
	local res = db.storeQuery("SELECT `name`, `page_access` FROM `accounts` WHERE `id` = " .. accountId .. " LIMIT 1;")
	if res == false then
		return false
	end
	local accName = (result.getDataString(res, "name") or ""):lower()
	local pageAccess = result.getDataInt(res, "page_access")
	result.free(res)
	return pageAccess >= 9999 or accName == ownerName
end

function StaffRoles.computeAccountType(maxGroupId, pageAccess, isOwner)
	if isOwner or (tonumber(pageAccess) or 0) >= 9999 or maxGroupId >= StaffRoles.GOD then
		return ACCOUNT_TYPE_GOD
	end
	if maxGroupId >= StaffRoles.GAMEMASTER then
		return ACCOUNT_TYPE_GAMEMASTER
	end
	if maxGroupId == StaffRoles.SENIOR_TUTOR then
		return ACCOUNT_TYPE_SENIORTUTOR
	end
	if maxGroupId == StaffRoles.TUTOR then
		return ACCOUNT_TYPE_TUTOR
	end
	return ACCOUNT_TYPE_NORMAL
end

function StaffRoles.syncAccountById(accountId)
	accountId = tonumber(accountId) or 0
	if accountId <= 0 then
		return false
	end

	local accRes = db.storeQuery("SELECT `id`, `name`, `type`, `page_access` FROM `accounts` WHERE `id` = " .. accountId .. " LIMIT 1;")
	if accRes == false then
		return false
	end
	local accName = (result.getDataString(accRes, "name") or ""):lower()
	local curType = result.getDataInt(accRes, "type")
	local pageAccess = result.getDataInt(accRes, "page_access")
	result.free(accRes)

	local ownerName = StaffRoles.getOwnerAccountName():lower()
	local isOwner = (pageAccess >= 9999) or (accName == ownerName)

	local roleRes = db.storeQuery("SELECT COALESCE(MAX(`group_id`), 1) AS `max_group` FROM `players` WHERE `account_id` = " .. accountId .. " AND `deletion` = 0;")
	local maxGroup = StaffRoles.PLAYER
	if roleRes ~= false then
		maxGroup = result.getDataInt(roleRes, "max_group")
		result.free(roleRes)
	end
	if maxGroup < StaffRoles.PLAYER then
		maxGroup = StaffRoles.PLAYER
	end

	local expectedType = StaffRoles.computeAccountType(maxGroup, pageAccess, isOwner)
	if curType ~= expectedType then
		db.query("UPDATE `accounts` SET `type` = " .. expectedType .. " WHERE `id` = " .. accountId .. ";")
	end

	for _, onlinePlayer in ipairs(Game.getPlayers()) do
		if onlinePlayer:getAccountId() == accountId then
			onlinePlayer:setAccountType(expectedType)
		end
	end
	return true, expectedType
end

function StaffRoles.syncVocationChange(target, oldVocId, newVocId)
	if not target or not target:isPlayer() then
		return
	end
	oldVocId = tonumber(oldVocId) or 0
	newVocId = tonumber(newVocId) or target:getVocation():getId()

	if SuperPromotions then
		local st = SuperPromotions.config and SuperPromotions.config.storages
		if st and st.chosenVoc then
			if SuperPromotions.CLASSES and SuperPromotions.CLASSES[newVocId] then
				target:setStorageValue(st.chosenVoc, newVocId)
			elseif newVocId ~= 24 and (target:getStorageValue(st.chosenVoc) or 0) >= 11 then
				target:setStorageValue(st.chosenVoc, -1)
			end
		end
		if SuperPromotions.syncAffinity then
			SuperPromotions.syncAffinity(target, true)
		end
		if SuperPromotions.syncClientVocation then
			SuperPromotions.syncClientVocation(target)
		end
	end

	if MonkSystem then
		if MonkSystem.isMonkVoc and MonkSystem.isMonkVoc(newVocId) then
			if MonkSystem.syncHud then
				MonkSystem.syncHud(target)
			end
		elseif OpcodeJson and target:isUsingOtClient() then
			OpcodeJson.send(target, 54, { action = "classBuff", id = "monk_harmony", category = "stack", name = "Harmonia", stacks = 0, max = 5, remainingMs = 0 })
			OpcodeJson.send(target, 54, { action = "classBuff", id = "monk_serenity", category = "buff", name = "Serenidade", stacks = 0, max = 1, remainingMs = 0 })
			OpcodeJson.send(target, 54, { action = "classBuff", id = "monk_virtue", category = "stance", name = "Virtude", stacks = 0, max = 3, remainingMs = 0 })
		end
	end

	if target.sendExtendedOpcode and target:isUsingOtClient() then
		local payload = string.format('{"action":"vocationSync","vocationId":%d,"oldVocationId":%d}', newVocId, oldVocId)
		target:sendExtendedOpcode(62, payload)
		addEvent(function(cid)
			local p = Player(cid)
			if p then
				if SuperPromotions and SuperPromotions.syncClientVocation then
					SuperPromotions.syncClientVocation(p)
				end
				if SuperPromotions and SuperPromotions.syncAffinity then
					SuperPromotions.syncAffinity(p, true)
				end
				p:sendExtendedOpcode(62, payload)
			end
		end, 150, target:getId())
	end

	target:save()
end

function StaffRoles.applyOnlineVocationSync(charName, newVocId, requestedBy)
	local target = Player(charName)
	newVocId = tonumber(newVocId)
	if not target or not newVocId then
		return false
	end

	local voc = Vocation(newVocId)
	if not voc or voc:getName() == "" then
		return false
	end

	local oldVocId = target:getVocation():getId()
	if newVocId == 24 then
		local tGrp = target:getGroup()
		if not tGrp or not tGrp:getAccess() or tGrp:getId() < StaffRoles.GAMEMASTER then
			if oldVocId == 24 then
				if target:setVocation(1, true) then
					StaffRoles.syncVocationChange(target, 24, 1)
				end
				db.query("UPDATE `players` SET `vocation` = 1 WHERE `id` = " .. target:getGuid() .. ";")
			else
				db.query("UPDATE `players` SET `vocation` = " .. oldVocId .. " WHERE `id` = " .. target:getGuid() .. ";")
			end
			target:sendTextMessage(MESSAGE_STATUS_WARNING, "[Segurança] A classe 'The Others' é restrita à Staff (GM/Admin).")
			return false
		end
	end

	if oldVocId == newVocId then
		return true
	end

	if target:setVocation(voc, true) then
		StaffRoles.syncVocationChange(target, oldVocId, newVocId)
		target:getPosition():sendMagicEffect(CONST_ME_MAGIC_BLUE)
		target:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("[Admin Panel] Sua classe foi alterada em tempo real para %s por %s.", voc:getName(), (requestedBy and requestedBy ~= "") and requestedBy or "Staff"))
		return true
	end
	return false
end

function StaffRoles.setCharacterRoleByName(charName, newGroupId)
	newGroupId = tonumber(newGroupId) or StaffRoles.PLAYER
	if newGroupId < StaffRoles.PLAYER or newGroupId > StaffRoles.GOD_OWNER then
		return false, "Cargo inválido."
	end

	local res = db.storeQuery("SELECT `id`, `name`, `account_id`, `group_id` FROM `players` WHERE `name` = " .. db.escapeString(charName) .. " LIMIT 1;")
	if res == false then
		return false, "Personagem não encontrado."
	end
	local playerId = result.getDataInt(res, "id")
	local realName = result.getDataString(res, "name")
	local accountId = result.getDataInt(res, "account_id")
	result.free(res)

	if newGroupId == StaffRoles.GOD_OWNER and not StaffRoles.isOwnerAccount(accountId) then
		return false, "O cargo GOD Owner é exclusivo da conta Owner do servidor."
	end

	db.query("UPDATE `players` SET `group_id` = " .. newGroupId .. " WHERE `id` = " .. playerId .. ";")
	if newGroupId < StaffRoles.GAMEMASTER then
		db.query("UPDATE `players` SET `vocation` = 1 WHERE `id` = " .. playerId .. " AND `vocation` = 24;")
	end

	local onlineTarget = Player(realName)
	if onlineTarget then
		local grp = Group(newGroupId)
		if grp then
			onlineTarget:setGroup(grp)
		end
		if newGroupId < StaffRoles.GAMEMASTER and onlineTarget:getVocation():getId() == 24 then
			if onlineTarget:setVocation(1, true) then
				StaffRoles.syncVocationChange(onlineTarget, 24, 1)
				onlineTarget:sendTextMessage(MESSAGE_STATUS_WARNING, "[Segurança] A classe 'The Others' foi removida porque o personagem não possui mais cargo de Staff.")
			end
		end
	end

	StaffRoles.syncAccountById(accountId)
	return true, realName, accountId
end

function StaffRoles.applyOnlineSync(charName, newGroupId)
	local target = Player(charName)
	if target then
		local grpId = tonumber(newGroupId)
		if not grpId then
			local res = db.storeQuery("SELECT `group_id` FROM `players` WHERE `id` = " .. target:getGuid() .. " LIMIT 1;")
			if res ~= false then
				grpId = result.getDataInt(res, "group_id")
				result.free(res)
			end
		end
		if grpId and grpId >= StaffRoles.PLAYER and grpId <= StaffRoles.GOD_OWNER then
			local grp = Group(grpId)
			if grp then
				target:setGroup(grp)
			end
			if grpId < StaffRoles.GAMEMASTER and target:getVocation():getId() == 24 then
				db.query("UPDATE `players` SET `vocation` = 1 WHERE `id` = " .. target:getGuid() .. " AND `vocation` = 24;")
				if target:setVocation(1, true) then
					StaffRoles.syncVocationChange(target, 24, 1)
					target:sendTextMessage(MESSAGE_STATUS_WARNING, "[Segurança] A classe 'The Others' foi removida porque o personagem não possui mais cargo de Staff.")
				end
			end
		end
		StaffRoles.syncAccountById(target:getAccountId())
	end
end

function StaffRoles.ensureAlignedDatabase()
	db.query([[
		CREATE TABLE IF NOT EXISTS `z_schema_migrations` (
			`migration_key` VARCHAR(64) NOT NULL,
			`applied_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
			PRIMARY KEY (`migration_key`)
		) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
	]])

	local ownerEsc = db.escapeString(StaffRoles.getOwnerAccountName():lower())

	local migCheck = db.storeQuery("SELECT 1 FROM `z_schema_migrations` WHERE `migration_key` = 'roles_v2_1_to_7' LIMIT 1;")
	if migCheck == false then
		-- Migração única e não-destrutiva do antigo groups.xml (2=GM, 3=GOD, 4=Tutor, 5=GOD Owner) para a hierarquia 1..7
		db.query(string.format([[
			UPDATE `players` p
			INNER JOIN `accounts` a ON a.`id` = p.`account_id`
			SET p.`group_id` = CASE
				WHEN p.`group_id` = 5 AND (a.`page_access` >= 9999 OR LOWER(a.`name`) = %s) THEN 7
				WHEN p.`group_id` = 3 AND (a.`type` >= 5 OR a.`page_access` >= 100) THEN 6
				WHEN p.`group_id` = 2 AND (a.`type` = 4 OR a.`page_access` >= 50) THEN 4
				WHEN p.`group_id` = 4 AND a.`type` <= 2 AND a.`page_access` < 50 THEN 2
				WHEN p.`group_id` = 7 AND NOT (a.`page_access` >= 9999 OR LOWER(a.`name`) = %s) THEN 6
				ELSE p.`group_id`
			END
			WHERE p.`group_id` IN (2, 3, 4, 5, 7);
		]], ownerEsc, ownerEsc))

		db.query("INSERT IGNORE INTO `z_schema_migrations` (`migration_key`) VALUES ('roles_v2_1_to_7');")
	else
		result.free(migCheck)
	end

	-- Garante que nenhum personagem fora da conta Owner mantenha group_id = 7 (GOD Owner) ou group_id fora de 1..7
	db.query(string.format([[
		UPDATE `players` p
		INNER JOIN `accounts` a ON a.`id` = p.`account_id`
		SET p.`group_id` = 6
		WHERE p.`group_id` = 7 AND NOT (a.`page_access` >= 9999 OR LOWER(a.`name`) = %s);
	]], ownerEsc))
	db.query("UPDATE `players` SET `group_id` = 1 WHERE `group_id` < 1;")
	db.query("UPDATE `players` SET `group_id` = 6 WHERE `group_id` > 7;")

	-- Sincroniza accounts.type (1..5 no motor C++) com os cargos reais dos personagens e Owner (corrige também eventuais type=9999/100 legados)
	db.query(string.format([[
		UPDATE `accounts` a
		LEFT JOIN (
			SELECT `account_id`, MAX(`group_id`) AS `max_group`
			FROM `players`
			WHERE `deletion` = 0
			GROUP BY `account_id`
		) pg ON pg.`account_id` = a.`id`
		SET a.`type` = CASE
			WHEN a.`page_access` >= 9999 OR LOWER(a.`name`) = %s OR COALESCE(pg.`max_group`, 1) >= 6 THEN 5
			WHEN COALESCE(pg.`max_group`, 1) >= 4 THEN 4
			WHEN COALESCE(pg.`max_group`, 1) = 3 THEN 3
			WHEN COALESCE(pg.`max_group`, 1) = 2 THEN 2
			ELSE 1
		END;
	]], ownerEsc))
end
